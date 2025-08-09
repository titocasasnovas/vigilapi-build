#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
source ./conf.sh
mkdir -p ../dist
IMG="$PWD/../dist/$(basename "$IMAGE_FILE")"
rm -f "$IMG"
truncate -s ${IMAGE_SIZE}M "$IMG"
LOOP=$(losetup --show -fP "$IMG")
echo "Created loop device: $LOOP"
# Partition: p1 boot FAT32, p2 root ext4
parted -s "$LOOP" mklabel msdos
parted -s "$LOOP" mkpart primary fat32 1MiB ${BOOT_SIZE}MiB
parted -s "$LOOP" mkpart primary ext4 ${BOOT_SIZE}MiB 100%
partprobe "$LOOP"
sleep 1
BOOT_DEV=${LOOP}p1
ROOT_DEV=${LOOP}p2
mkfs.vfat -n BOOT "$BOOT_DEV"
mkfs.ext4 -L ROOTFS "$ROOT_DEV"
mkdir -p mnt/boot mnt/root
mount "$ROOT_DEV" mnt/root
debootstrap --arch=$ARCH --foreign $DIST mnt/root $MIRROR
# If cross architecture, copy qemu-user-static
if [ ! -f /usr/bin/qemu-aarch64-static ]; then
  echo "Please install qemu-user-static for cross-arch chroot"
  exit 1
fi
cp /usr/bin/qemu-aarch64-static mnt/root/usr/bin/
mount -t proc /proc mnt/root/proc || true
mount --rbind /sys mnt/root/sys || true
mount --rbind /dev mnt/root/dev || true
chroot mnt/root /debootstrap/debootstrap --second-stage
# Basic apt setup inside chroot (install systemd, ssh, python, etc)
cat > mnt/root/tmp/install_pkgs.sh <<'EOS'
#!/bin/bash
set -e
apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends systemd-sysv ssh net-tools iproute2 locales ca-certificates wget curl       python3 python3-venv python3-pip git sqlite3 ffmpeg gstreamer1.0-tools       libgstreamer1.0-dev libgstreamer-plugins-base1.0-dev       qtwayland5 qml-module-qtquick-controls2 qml-module-qtquick-window2       libopencv-dev python3-opencv rclone
# create vigil user
useradd -m -s /bin/bash vigil || true
echo "vigil:vigil" | chpasswd || true
mkdir -p /opt/vigilpi
EOS
chmod +x mnt/root/tmp/install_pkgs.sh
chroot mnt/root /bin/bash /tmp/install_pkgs.sh
# Copy boot firmware (this step fetches official Raspberry Pi boot files)
mkdir -p mnt/boot
# Note: fetching firmware requires internet; use raspbian/rpi-boot repack or allow user to copy files into build/boot_firmware
if [ -d boot_firmware ]; then
  cp -a boot_firmware/* mnt/boot/
else
  echo "Please populate build/boot_firmware with Raspberry Pi boot files (kernel7l, firmware) or provide internet to fetch them."
  echo "Continuing without boot firmware. You will need to copy boot files manually into the final image's boot partition."
fi
# Install userland files into /opt/vigilpi
mkdir -p mnt/root/opt/vigilpi
rsync -a --exclude 'build/' ../opt/vigilpi/ mnt/root/opt/vigilpi/
# Enable services
mkdir -p mnt/root/etc/systemd/system
rsync -a ../systemd/ mnt/root/etc/systemd/system/
# Cleanup
chroot mnt/root apt-get clean
umount -l mnt/root/proc || true
umount -l mnt/root/sys || true
umount -l mnt/root/dev || true
rm -f mnt/root/usr/bin/qemu-aarch64-static
umount mnt/root
echo "Image assembled at $IMG (loop $LOOP). You still need to copy boot files into the FAT partition."
losetup -d "$LOOP"
