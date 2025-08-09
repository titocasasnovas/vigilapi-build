#!/bin/bash
# Edit variables before running mkimage.sh if needed
IMAGE_SIZE=4096        # MB
IMAGE_FILE=dist/vigilapi-rpi4.img
DIST=bullseye
ARCH=arm64
MIRROR="http://deb.debian.org/debian"
BOOT_SIZE=256          # MB
