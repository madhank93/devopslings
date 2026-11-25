#!/bin/bash
# Loop and device-mapper devices belong to the host kernel and outlive the box.
# Release the ones backed by this box's files; `losetup -j` matches device and
# inode, not path, so host loops and those of other boxes are left alone.
# Devices still mounted are only marked for removal here (deferred dm removal,
# loop autoclear); the kernel frees them once the box's mount namespace goes.
for dev in $(losetup -lnO NAME); do
  f=$(losetup -lnO BACK-FILE "$dev" 2>/dev/null) || continue
  [ -e "$f" ] && losetup -j "$f" | grep -q "^$dev:" || continue
  for h in /sys/block/"${dev#/dev/}"/holders/*; do
    [ -e "$h" ] && dmsetup remove --deferred "$(cat "$h/dm/name")"
  done
  losetup -d "$dev"
done
exit 0
