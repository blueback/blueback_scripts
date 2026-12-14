#!/bin/bash

if [ "$#" -ne 1 ]; then
  echo "Usage $0 <mnt/umnt>"
  exit 1
fi

if [ "$1" = "mnt" ]; then
  sudo lsblk
  echo "Enter device path"
  read device_path
  sudo cryptsetup luksOpen ${device_path} my_encr
  sudo mount /dev/mapper/my_encr /mnt/my_encr_ext4/
else
  sudo lsblk
  sudo umount /mnt/my_encr_ext4/
  sudo cryptsetup luksClose my_encr
fi
