#!/bin/bash
# Loop and device-mapper devices belong to the host kernel and outlive the box.
#
# Default (ExecStop): release loops backed by this box's files. `losetup -j`
# matches device and inode, not path, so host loops and other boxes' are left
# alone. Devices still mounted are only marked for removal (deferred dm
# removal, loop autoclear); the kernel frees them once the mount namespace goes.
#
# --orphans (ExecStart): release loops a SIGKILLed box left behind. Nothing has
# attached a loop yet at boot, and container_name allows one box at a time, so
# any loop backed by a lesson path belongs to a dead box. The path list is
# explicit because the host's own loops (snaps) also live under /var/lib.
lesson_file='^/var/lib/(devopslings-[^/]*\.img|(vault|iolab|biolab|storage-drill)/[^/]*)$'

release() {
  local dev=$1 h
  [ -b "$dev" ] || mknod "$dev" b 7 "${dev#/dev/loop}"
  for h in /sys/block/"${dev#/dev/}"/holders/*; do
    [ -e "$h" ] && dmsetup remove $2 "$(cat "$h/dm/name")"
  done
  losetup -d "$dev"
}

losetup -lnO NAME,BACK-FILE | while read -r dev f; do
  if [ "$1" = --orphans ]; then
    [[ $f =~ $lesson_file ]] && release "$dev"
  else
    [ -e "$f" ] && losetup -j "$f" | grep -q "^$dev:" && release "$dev" --deferred
  fi
done
exit 0
