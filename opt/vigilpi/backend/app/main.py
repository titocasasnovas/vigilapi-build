# backend/app/main.py
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
import os, sqlite3, pathlib, json

app = FastAPI(title="VigilaPi API")

DB_PATH = "/var/lib/vigilpi/vigil.db"
os.makedirs(os.path.dirname(DB_PATH), exist_ok=True)

def init_db():
    if not os.path.exists(DB_PATH):
        conn = sqlite3.connect(DB_PATH)
        cur = conn.cursor()
        cur.execute('CREATE TABLE cameras (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT, source TEXT);')
        cur.execute('CREATE TABLE events (id INTEGER PRIMARY KEY AUTOINCREMENT, camera_id INTEGER, type TEXT, timestamp TEXT, meta TEXT);')
        conn.commit()
        conn.close()

init_db()

class CameraIn(BaseModel):
    name: str
    source: str

@app.get("/api/health")
async def health():
    return {"status": "ok"}

@app.get("/api/cameras")
async def list_cameras():
    conn = sqlite3.connect(DB_PATH)
    cur = conn.cursor()
    cur.execute("SELECT id, name, source FROM cameras")
    rows = cur.fetchall()
    conn.close()
    return [{"id":r[0],"name":r[1],"source":r[2]} for r in rows]

@app.post("/api/cameras")
async def add_camera(cam: CameraIn):
    conn = sqlite3.connect(DB_PATH)
    cur = conn.cursor()
    cur.execute("INSERT INTO cameras (name, source) VALUES (?,?)", (cam.name, cam.source))
    conn.commit()
    cid = cur.lastrowid
    conn.close()
    # systemd-start detector per camera (optional)
    return {"id": cid, "name": cam.name, "source": cam.source}
