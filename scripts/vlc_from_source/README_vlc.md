<h1 align="center">
Build VLC from scratch
</h1>

BUILD VLC
---------
1. following commands:-

        git clone https://github.com/videolan/vlc.git
        cd vlc
        ./bootstrap
        ./configure --enable-libavcodec --enable-libx264
        make
        sudo make install
