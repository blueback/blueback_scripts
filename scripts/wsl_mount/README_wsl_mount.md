<h1 align="center">
wsl mounting.
</h1>

WSL mounting
------------------------
1. To get the disks in the power shell as administrator

        Get-Disk

2. To mount the disk on wsl

        wsl --mount \\.\PHYSICALDRIVE1

    after this you will be able to see the disk inside wsl using:

        sudo lsblk

3. To unmount the disk on wsl

        wsl --unmount \\.\PHYSICALDRIVE1

USBIPD mounting
------------------------
1. Install usbipd in windows powershell:-

        winget install usbipd
2. Find the device's busid:-

        usbipd list
3. Bind/attach the drive:-

        usbipd bind --busid 2-4
        usbipd attach --wsl --busid 2-4
4. Detach the drive:-

        usbipd detach --busid 2-4
