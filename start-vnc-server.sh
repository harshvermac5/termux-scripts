#!/data/data/com.termux/files/usr/bin/sh

# Make environment predictable
export HOME=/data/data/com.termux/files/home
export PATH=/data/data/com.termux/files/usr/bin

/data/data/com.termux/files/usr/bin/vncserver \
  -listen :1 \
  -geometry 1920x1080


