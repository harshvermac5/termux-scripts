#!/data/data/com.termux/files/usr/bin/sh

# Make environment predictable (important for widgets)
export HOME=/data/data/com.termux/files/home
export PATH=/data/data/com.termux/files/usr/bin

# List active VNC sessions
vncserver -list

# Kill all known VNC sessions
for disp in $(vncserver -list | awk '/:/ {print $1}'); do
    vncserver -kill "$disp"
done

# Clean any leftover lock files
rm -f /data/data/com.termux/files/usr/tmp/.X*-lock
rm -rf /data/data/com.termux/files/usr/tmp/.X11-unix/X*

echo "✅ All VNC sessions terminated and locks cleaned."

