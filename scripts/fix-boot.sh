#!/bin/bash
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Mr8rock (V90S adaptation author)
# See LICENSE-MIT. Upstream KNULLI / slot components are NOT redistributed here.
# Repair a corrupted /boot/bootlogo.bmp and re-align the two logo copies.
# Run on device as root (via ADB), or from an ES Ports entry.

LOG=/userdata/system/logs/fix-boot.log
mkdir -p /userdata/system/logs
{
  echo "=== fix-boot $(date) ==="
  mount | grep -E '/boot ' || true
  echo "-- current logos --"
  md5sum /boot/bootlogo.bmp /boot/bootlogo.baseos.bmp /userdata/slot/Config/bootlogo.bmp 2>&1 || true

  # Ensure /boot is writable
  mount -o remount,rw,noatime /boot 2>&1 || true

  # Try FAT32 repair if available
  BOOTDEV="$(awk '$2=="/boot"{print $1}' /proc/mounts | head -1)"
  if [ -n "$BOOTDEV" ] && command -v fsck.vfat >/dev/null 2>&1; then
      umount /boot >/dev/null 2>&1 || true
      fsck.vfat -a -y "$BOOTDEV" 2>&1 || true
      mount -t vfat -o rw,noatime "$BOOTDEV" /boot 2>&1 || true
  fi

  # Remove the damaged logo and restore from the known-good original backup
  rm -f /boot/bootlogo.bmp /boot/bootlogo.tmp 2>&1 || true
  if [ -f /boot/bootlogo.baseos.bmp ]; then
      cp -f /boot/bootlogo.baseos.bmp /boot/bootlogo.bmp 2>&1 || true
  elif [ -f /userdata/slot/Config/bootlogo.bmp ]; then
      cp -f /userdata/slot/Config/bootlogo.bmp /boot/bootlogo.bmp 2>&1 || true
  fi
  sync

  # Keep Slot's Config copy byte-identical so bootlogo::refresh() never writes /boot
  if [ -f /boot/bootlogo.bmp ]; then
      cp -f /boot/bootlogo.bmp /userdata/slot/Config/bootlogo.bmp 2>&1 || true
  fi
  sync

  # Ensure boot-custom.sh has LF endings and bind mount is present
  if [ -f /boot/boot-custom.sh ]; then
      sed -i 's/\r$//' /boot/boot-custom.sh
      grep -q 'S65values4boot' /boot/boot-custom.sh && echo "boot-custom.sh OK" || echo "boot-custom.sh MISSING GUARD"
  fi
  mount -o remount,ro,noatime /boot 2>&1 || true
  echo "-- final logos --"
  md5sum /boot/bootlogo.bmp /boot/bootlogo.baseos.bmp /userdata/slot/Config/bootlogo.bmp 2>&1 || true
  echo "=== done $(date) ==="
} >> "$LOG" 2>&1
cat "$LOG"
