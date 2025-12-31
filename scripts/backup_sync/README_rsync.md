To back using rsync
===================
    rsync -avh --progress /mnt/external_drive ~/backup

To exclude a file wildcard
==========================
    rsync -avh --progress --exclude="*.log" /mnt/external_drive ~/backup

To exclude from a exclude list
==============================
    rsync -avh --progress --exclude-from="exclude.txt" /mnt/external_drive ~/backup

To exclude hidden files
=======================
    rsync -avh --progress --exclude=".*" /mnt/external_drive ~/backup

To keep trying rsync
=======================
create a script as follows:-

    #!/usr/bin/bash
    while ! rsync -avhP username@remote_host:/path/to/source/dir /path/to/dest/dir; do
        echo "Transfer failed. Retrying in 1 seconds..."
        sleep 1
    done
