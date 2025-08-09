INSTALL.md
==========
After you flash the produced image to the SD card and boot the Raspberry Pi:

1) First-boot checklist
   - Connect via HDMI or SSH (ssh enabled by default).
   - Default user: vigil  (please change immediately)
   - Network: ensure /etc/netplan or dhcpcd configured (the image sets DHCP).

2) Access the UI
   - The QtWayland UI should start automatically on display :0.
   - If headless, access the FastAPI backend at http://<pi-ip>:8000 and UI remote view is available.

3) Add cameras
   - USB cameras auto-detected. For IP cameras, add RTSP URL in the UI or via API:
     POST /api/cameras { "name": "cam1", "source": "rtsp://..." }

4) Configure rclone (cloud sync)
   - Run: sudo -u vigil /opt/vigilpi/bin/vigil-rclone-config
   - Follow rclone config instructions (uses rclone interactive OAuth).

5) Change default credentials and enable HTTPS
   - Use the UI or CLI to change admin password.
   - To enable HTTPS, place certs in /etc/ssl/vigilpi/ or configure `caddy` via /etc/caddy/Caddyfile.

6) Logs and rotation
   - Logs in /var/log/vigilpi/ and SQLite DB in /var/lib/vigilpi/vigil.db
   - Review retention settings in /etc/vigilpi/config.yaml

Support
  - See docs/ for API and developer guides.
