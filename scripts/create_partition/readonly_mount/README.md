command to open drive readonly
===================================
1. Disable automatic mounting from your desktop environment.

        echo $XDG_CURRENT_DESKTOP
        echo $DESKTOP_SESSION
        # should print gnome or kde

        # For gnome get the settings:-
        gsettings get org.gnome.desktop.media-handling automount
        gsettings get org.gnome.desktop.media-handling automount-open

        # Then set the settings to false:-
        gsettings set org.gnome.desktop.media-handling automount false
        gsettings set org.gnome.desktop.media-handling automount-open false

2. Make the entire USB device readonly:-
    1. identify the drive:-
    
            lsblk -o NAME,SIZE,MODEL,RO,TYPE,FSTYPE,MOUNTPOINTS
    2. Read-only entire USB device:-
    
            sudo blockdev --setro /dev/sdb
    3. verify:-

            # output should be 1
            sudo blockdev --getro /dev/sdb

            # inspect again, the parent device should show RO=1
            lsblk -o NAME,RO,TYPE,FSTYPE,MOUNTPOINTS /dev/sdb
2. Make the encrypted block device read-only
    1. luks open readonly:-

            sudo cryptsetup open --readonly /dev/sdb1 usbdata
    2. check its readonly by seeing "1" for the following command

            sudo blockdev --getro /dev/mapper/usbdata
3. Mount ext4 read-only without journal replay
    1. mount:-

            sudo mkdir -p /mnt/usbdata
            sudo mount -o ro,noload /dev/mapper/usbdata /mnt/usbdata

            ## Here:
            ##     ro: Mount filesystem read-only.
            ##     noload: Prevent ext4 journal loading/replay.

    2. Verify: (expect output "ro")

            findmnt /mnt/usbdata
4. Closing the device:-

        sudo umount /mnt/usbdata
        sudo cryptsetup close usbdata
    1. if unmount was unsuccessfull try to check if any process is using the drive:-
    
            sudo lsof +f -- /mnt/usbdata
            # or
            sudo fuser -vm /mnt/usbdata
