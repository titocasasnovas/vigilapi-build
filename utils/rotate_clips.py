#!/usr/bin/env python3
# utils/rotate_clips.py
import os, shutil, time
BASE="/var/lib/vigilpi/storage"
MAX_BYTES = 10 * 1024**3
def dir_size(path):
    total=0
    for root,dirs,files in os.walk(path):
        for f in files:
            try:
                total += os.path.getsize(os.path.join(root,f))
            except:
                pass
    return total
while True:
    size = dir_size(BASE)
    if size <= MAX_BYTES:
        break
    # delete oldest file
    candidates=[]
    for root,dirs,files in os.walk(BASE):
        for f in files:
            p=os.path.join(root,f)
            candidates.append((os.path.getmtime(p),p))
    if not candidates:
        break
    candidates.sort()
    oldest=candidates[0][1]
    print("Deleting", oldest)
    try:
        os.remove(oldest)
    except:
        pass
