#!/usr/bin/env python3
# opt/vigilpi/bin/detector.py
import argparse, cv2, time, os, sqlite3
from datetime import datetime, timezone

DB="/var/lib/vigilpi/vigil.db"

parser = argparse.ArgumentParser()
parser.add_argument("--camera", required=True, help="camera device or RTSP url")
args = parser.parse_args()
source = args.camera

# very simple loop
cap = cv2.VideoCapture(source)
if not cap.isOpened():
    print("Cannot open", source)
    exit(2)
fgbg = cv2.createBackgroundSubtractorMOG2(history=500, varThreshold=16, detectShadows=False)
MIN_AREA = 5000

def log_event(camera_id, typ, meta=""):
    try:
        conn = sqlite3.connect(DB)
        cur = conn.cursor()
        ts = datetime.now(timezone.utc).astimezone().isoformat()
        cur.execute("INSERT INTO events (camera_id, type, timestamp, meta) VALUES (?,?,?,?)", (camera_id, typ, ts, meta))
        conn.commit()
        conn.close()
    except Exception as e:
        print("log error", e)

cam_id = 0
while True:
    ret, frame = cap.read()
    if not ret:
        time.sleep(0.5)
        continue
    gray = cv2.cvtColor(frame, cv2.COLOR_BGR2GRAY)
    blur = cv2.GaussianBlur(gray, (5,5), 0)
    fgmask = fgbg.apply(blur)
    _, th = cv2.threshold(fgmask, 244, 255, cv2.THRESH_BINARY)
    kernel = cv2.getStructuringElement(cv2.MORPH_RECT, (3,3))
    th = cv2.morphologyEx(th, cv2.MORPH_OPEN, kernel, iterations=1)
    contours, _ = cv2.findContours(th, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
    detected = False
    for cnt in contours:
        if cv2.contourArea(cnt) > MIN_AREA:
            detected = True
            break
    if detected:
        print("Motion detected at", datetime.now().isoformat())
        log_event(cam_id, "motion", "area")
        # save snapshot
        os.makedirs("/var/lib/vigilpi/storage/snapshots", exist_ok=True)
        fname = "/var/lib/vigilpi/storage/snapshots/snap-%s.jpg" % datetime.now().strftime("%Y%m%d-%H%M%S")
        cv2.imwrite(fname, frame)
        # sleep to avoid spamming
        time.sleep(5)
    time.sleep(0.05)
