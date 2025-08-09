VigilaPi - MVP repository skeleton
==================================
This repository contains a complete **userland** skeleton and build scripts to produce
a bootable Raspberry Pi SD image for the VigilaPi project. **Important:** building
a fully bootable image requires downloading Raspberry Pi firmware, kernel and packages,
and running the build scripts on a Linux machine with internet access (see BUILD.md).

What is included:
- build/ scripts to create a rootfs using debootstrap (Debian) and assemble an image.
- a minimal systemd-based init layout and units for backend/UI/services.
- FastAPI backend application (backend/) with basic endpoints.
- QML UI skeleton (ui/) for QtQuick LiveView.
- OpenCV-based motion detection worker.
- utilities: rclone config template, example systemd units, rotate script, watchdog.
- INSTALL.md and BUILD.md with step-by-step instructions you must run locally.

IMPORTANT NOTES:
- I cannot provide prebuilt Raspberry Pi kernel blobs or firmware in this environment.
  The build script will automatically fetch the official Raspberry Pi kernel/boot files
  when you run it locally (internet required).
- To produce a final .img you must run `build/mkimage.sh` on a Debian/Ubuntu host with
  sudo access. The script uses debootstrap and apt to populate rootfs.

After running the build script locally you will get a file:
  dist/vigilapi-rpi4.img
which you can write to an SD card with `dd`:
  sudo dd if=dist/vigilapi-rpi4.img of=/dev/sdX bs=4M status=progress conv=fsync

See BUILD.md for full build and prerequisites.
