command to Create partition
===================================
1. Install the tools:-

        # for Ubuntu
        sudo apt update
        sudo apt install --reinstall coreutils
        sudo apt install gdisk cryptsetup e2fsprogs f3
        sudo apt install usbutils
        suto apt install smartmontools

        # for Arch Linux:-
        sudo pacman -Syu
        sudo pacman -S coreutils
        sudo pacman -S f3 e2fsprogs cryptsetup gptfdisk parted smartmontools
        sudo pacman -S usbutils
        sudo systemctl enable --now smartd.service

2. Identify device:-

        lsblk -o NAME,SIZE,TYPE,FSTYPE,MODEL,TRAN,MOUNTPOINTS

        # Prefer identifying the device through its persistent /dev/disk/by-id/
        # path rather than assuming it is /dev/sdb.
        ls -l /dev/disk/by-id/usb-*

        # setenv DEV
        DEV=/dev/sdb

3. Find smart info:-

        sudo smartctl -x "$DEV"

4. Displays the physical USB device hierarchy (topology) in Linux as a tree:-

        sudo lsusb -t
5. Next, perform a quick capacity authenticity test,
   This destroys existing data and tests whether the reported capacity is genuine.

        sudo f3probe --destructive --time-ops "$DEV"
6. First ensure no partitions are mounted and no LUKS mappings remain open.

        lsblk "$DEV"
7. Find bad blocks:-
    1. Install badblocks

            sudo apt install e2fsprogs
    2. Run badblocks
    
            sudo badblocks -wsv -b 4096 "$DEV"
            # -w: destructive write-mode test.
            # -s: displays progress.
            # -v: verbose output.
            # -b 4096: uses 4 KiB blocks.
            # It can take several hours depending on the drive capacity and speed.
8. Create a GPT partition table:-
    1. Wipe the disk, erase old partition signatures and GPT structures:
    
            sudo sgdisk --zap-all "$DEV"
            sudo wipefs --all "$DEV"
    2. Create gpt table:-
    
            sudo parted "$DEV" --script mklabel gpt
    3. Make primary partition:-
    
            sudo parted "$DEV" --script mkpart primary 1MiB 100%
    4. Set partition 1 and raid off
    
            sudo parted "$DEV" --script set 1 raid off
    5. Check the result:-

            sudo parted "$DEV" print
    6. Partprobe

            sudo partprobe "$DEV"
    7. Pauses execution until the Linux device manager
       (udev) finishes processing all pending hardware events in its queue

            sudo udevadm settle
    8. Check disk status:-

            sudo sgdisk -v "$DEV"
            lsblk -f "$DEV"
9. Create LUKS2 encryption:-
    1. Initialize luks2:-

            sudo cryptsetup luksFormat --type luks2 --pbkdf argon2id /dev/sdb1

    2. Inspect the resulting encryption metadata

            sudo cryptsetup luksDump /dev/sdb1
    3. Open the encrypted partition:-

            sudo cryptsetup open /dev/sdb1 usbcrypt
    4. Create ext4 filesystem:-

            sudo mkfs.ext4 -L USB_DATA /dev/mapper/usbcrypt
    5. Inspect it:-

            sudo dumpe2fs -h /dev/mapper/usbcrypt
    6. Check the filesystem, if its clean:-

            sudo e2fsck -f /dev/mapper/usbcrypt
            # A newly created filesystem should pass without errors.
    7. Mount:-

            sudo mkdir -p /mnt/usbdata
            sudo mount /dev/mapper/usbcrypt /mnt/usbdata/
    8. Unmount:-

            sudo umount /mnt/usbdata/
    9. Close the encrypted partition:-

            sudo cryptsetup close usbcrypt
10. Test the complete encrypted storage path using F3(Fight Flash Fraud)
    1. Install:-

            sudo apt install f3
    2. Open the encrypted partition:-

            sudo cryptsetup open /dev/sdb1 usbcrypt
    3. Mount:-

            sudo mkdir -p /mnt/usbdata
            sudo mount /dev/mapper/usbcrypt /mnt/usbdata
    4. Write test data untill the drive is full:-

            sudo f3write /mnt/usbdata
    5. Read and verify the testdata:-

            sudo f3read /mnt/usbdata
            # Check the results carefully. There should be no corrupted, lost or overwritten data.
    7. Remove the testfile:-

            sudo rm -f /mnt/usbdata/*.h2w
    7. Sync so that it forces all buffered data currently held in your system's RAM (memory)
       to be immediately written to permanent storage devices

            sync
    8. Unmount:-

            sudo umount /mnt/usbdata
    9. Don't close the crypt yet, go to the next step
    This test also helps detect fake-capacity pendrives.
11. Final filesystem and encryption checks:-
    1. Run e2fsck

            sudo e2fsck -f /dev/mapper/usbcrypt
    2. Close the encrypted container

            sudo cryptsetup close secure_usb
    3. Check LUKS metadata one last time:

            sudo cryptsetup luksDump /dev/sdb1
    4. You should also make a LUKS2 header backup and store it securely, separately from the pendrive:

            sudo cryptsetup luksHeaderBackup /dev/sdb1 --header-backup-file luks2-header-backup.img
            # Keep your passphrase and header backup safe.

USB qualification checklist
===========================
1. SMART inspection completed, if supported.
2. F3 capacity test passed.
3. Full badblocks test completed with zero errors.
4. GPT verification successful.
5. LUKS2 container created successfully.
6. ext4 filesystem check clean.
7. F3 full-capacity write test passed.
8. F3 full-capacity read verification passed.
9. LUKS2 header backup stored separately.
10. Independent encrypted backup available.
