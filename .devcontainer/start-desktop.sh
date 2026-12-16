#!/usr/bin/env bash
set -u

VNC_PASSWORD="MyPass12"
RESOLUTION="1600x900"

# Clean up any old session
vncserver -kill :1 > /dev/null 2>&1 || true
pkill -f websockify > /dev/null 2>&1 || true
rm -f /tmp/.X1-lock /tmp/.X11-unix/X1
sudo mkdir -p /tmp/.X11-unix
sudo chmod 1777 /tmp/.X11-unix

# Password and session startup file
mkdir -p "$HOME/.vnc"
echo "$VNC_PASSWORD" | vncpasswd -f > "$HOME/.vnc/passwd"
chmod 600 "$HOME/.vnc/passwd"

cat > "$HOME/.vnc/xstartup" <<'EOF'
#!/bin/sh
unset SESSION_MANAGER
unset DBUS_SESSION_BUS_ADDRESS
exec dbus-launch --exit-with-session startxfce4
EOF
chmod +x "$HOME/.vnc/xstartup"

# Start the desktop and make it available in the browser on port 6080
vncserver :1 -geometry "$RESOLUTION" -depth 24 -localhost yes -SecurityTypes VncAuth
nohup websockify --web=/usr/share/novnc 6080 localhost:5901 > /tmp/websockify.log 2>&1 &

echo "Desktop started. Open port 6080 from the Ports tab."