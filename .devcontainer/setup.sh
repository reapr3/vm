#!/usr/bin/env bash
set -euo pipefail

sudo apt-get update
sudo apt-get install -y \
  xfce4 xfce4-goodies dbus-x11 \
  tigervnc-standalone-server tigervnc-common novnc websockify \
  arc-theme papirus-icon-theme fonts-dejavu fonts-noto \
  gedit curl wget unzip htop gnupg

# Firefox on Ubuntu 24.04 is a snap, which doesn't work in containers,
# so install the real .deb from Mozilla's repository instead.
sudo install -d -m 0755 /etc/apt/keyrings
wget -q https://packages.mozilla.org/apt/repo-signing-key.gpg -O- | sudo tee /etc/apt/keyrings/packages.mozilla.org.asc > /dev/null
echo "deb [signed-by=/etc/apt/keyrings/packages.mozilla.org.asc] https://packages.mozilla.org/apt mozilla main" | sudo tee /etc/apt/sources.list.d/mozilla.list > /dev/null
printf 'Package: *\nPin: origin packages.mozilla.org\nPin-Priority: 1000\n' | sudo tee /etc/apt/preferences.d/mozilla > /dev/null
sudo apt-get update
sudo apt-get install -y firefox

# Open the desktop directly from the port 6080 address
sudo ln -sf /usr/share/novnc/vnc.html /usr/share/novnc/index.html

# Dark theme, Papirus icons, and no compositor (faster over VNC)
XFCONF="$HOME/.config/xfce4/xfconf/xfce-perchannel-xml"
mkdir -p "$XFCONF"

cat > "$XFCONF/xsettings.xml" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xsettings" version="1.0">
  <property name="Net" type="empty">
    <property name="ThemeName" type="string" value="Arc-Dark"/>
    <property name="IconThemeName" type="string" value="Papirus-Dark"/>
  </property>
</channel>
EOF

cat > "$XFCONF/xfwm4.xml" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xfwm4" version="1.0">
  <property name="general" type="empty">
    <property name="use_compositing" type="bool" value="false"/>
    <property name="theme" type="string" value="Arc-Dark"/>
  </property>
</channel>
EOF

echo "---- Setup complete ----"
git --version
gh --version | head -n 1
node --version
python3 --version
# VS Code for the desktop
wget -qO- https://packages.microsoft.com/keys/microsoft.asc | gpg --dearmor | sudo tee /usr/share/keyrings/packages.microsoft.gpg > /dev/null
echo "deb [arch=amd64 signed-by=/usr/share/keyrings/packages.microsoft.gpg] https://packages.microsoft.com/repos/code stable main" | sudo tee /etc/apt/sources.list.d/vscode.list > /dev/null
sudo -E apt-get update
sudo -E apt-get install -y code
mkdir -p "$HOME/.local/share/applications"
cp /usr/share/applications/code.desktop "$HOME/.local/share/applications/"
sed -i 's|^Exec=/usr/share/code/code|Exec=/usr/share/code/code --no-sandbox --disable-gpu|' "$HOME/.local/share/applications/code.desktop"