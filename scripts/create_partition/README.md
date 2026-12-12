command to Create partition
===================================
1. Create a GPT partition table:-
    1. wipe the disk
    
            sudo wipefs -a /dev/sdb
    2. create gpt table:-
    
            sudo parted /dev/sdb --script mklabel gpt
    3. make primary partition:-
    
            sudo parted /dev/sdb --script mkpart primary 1MiB 100%
    4. set 1
    
            sudo parted /dev/sdb --script set 1
    5. partprobe

            sudo partprobe /dev/sdb
2. create LUKS2 encryption:-
    1. Initialize luks2:-

            sudo cryptsetup luksFormat --type luks2 /dev/sdb1
    2. open the encrypted partition:-

            sudo cryptsetup open /dev/sdb1 usbcrypt
    3. create ext4 filesystem:-

            sudo mkfs.ext4 -L USB_DATA /dev/mapper/usbcrypt
    4. mount:-

            sudo mkdir -p /mnt/usbdata
            sudo mount /dev/mapper/usbcrypt /mnt/usbdata/
    5. unmount:-

            sudo umount /mnt/usbdata/
    6. close the encrypted partition:-

            sudo cryptsetup close usbcrypt
