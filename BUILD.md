BUILD.md
========
Requirements (on the machine where you will build the image):
  - Debian/Ubuntu (20.04/22.04 recommended) or any x86_64 Linux with debootstrap
  - sudo privileges
  - debootstrap
  - qemu-user-static (for cross-arch chroot if building for arm64)
  - parted, losetup, kpartx, mkfs.vfat, mkfs.ext4
  - git, rsync, wget, curl, gzip, squashfs-tools (optional)

Quick build steps (high-level)
  1. Clone this repository on your Linux build host.
  2. Edit build/conf.sh to set variables (IMAGE_SIZE, DIST, MIRROR).
  3. Run: sudo ./build/mkimage.sh
     The script will:
       - create an empty image file
       - partition it (boot FAT + root ext4)
       - debootstrap a minimal Debian rootfs (arm64)
       - chroot and install packages (kernel headers, systemd, python, qt libs)
       - fetch Raspberry Pi boot firmware (from official repos) into boot partition
       - install our userland into /opt/vigilpi
       - enable systemd services
  4. After completion you'll find dist/vigilapi-rpi4.img ready to dd to an SD card.

Limitations & Warnings
  - The build downloads upstream packages and kernel/firmware. Check network and disk space.
  - Building a kernel optimized for Pi (recompile) is optional and not done by default.
  - This repository provides a working MVP userland; some hardware acceleration may require
    additional kernel modules.

After flashing:
  - Insert SD into Raspberry Pi 4 (8GB), connect network (Ethernet recommended for first boot),
    connect display/keyboard if needed.
  - Default user: vigil / vigil (change on first login)
  - The UI will automatically start on the attached display via Wayland/Qt (if hardware compatible).

See INSTALL.md for runtime configuration steps and initial setup.
