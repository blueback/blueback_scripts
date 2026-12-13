command to Create partition
===================================
1. Install the tools:-

        # for Ubuntu
        sudo apt update
        sudo apt install --reinstall coreutils

        # for Arch Linux:-
        sudo pacman -Syu
        sudo pacman -S coreutils
2. using dd for upfront allocation:-

        dd if=/dev/zero of=~/vault.img bs=1M count=10240 status=progress
        # if=/dev/zero: Reads continuous null bytes (zeros) as the input.
        # of=~/vault.img: Specifies the output file name.
        # bs=1M: Sets the block size to 1 megabyte.
        # count=10240: Copies 10,240 blocks (10240 × 1MB = 10GB).
        # status=progress: Displays transfer statistics while the command runs.

        # for 250GB
        # count=256000: Copies 256,000 blocks (256000 × 1MB = 250GB).
   or using truncate for lazy allocation:-

        truncate -s 250G ~/vault.img

3. Encrypt:-

        sudo cryptsetup luksFormat ~/vault.img
4. Format filesystem:-

        sudo cryptsetup open ~/vault.img my_vault
5. Fill the unlocked mapper device with zero:-

        sudo dd if=/dev/zero of=/dev/mapper/my_vault bs=4M status=progress

6. Format:-

        sudo mkfs.ext4 /dev/mapper/my_vault

7. Mount:-

        sudo mkdir -p /mnt/my_vault
        sudo mount /dev/mapper/my_vault /mnt/my_vault
        sudo chown -R "$USER:$USER" /mnt/my_vault

7. Unmont:-

        sudo umount /mnt/luks_virtual
8. Encrypt:-

        sudo cryptsetup close luks_virtual



