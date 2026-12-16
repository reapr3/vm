#!/usr/bin/env bash
set -euo pipefail

sudo apt-get update
sudo apt-get install -y gedit thunar xfce4-terminal curl wget unzip htop fonts-dejavu gnupg

# Firefox on Ubuntu 24.04 is a snap, which doesn't work in containers,
# so install the real .deb from Mozilla's repository instead.
sudo install -d -m 0755 /etc/apt/keyrings
wget -q https://packages.mozilla.org/apt/repo-signing-key.gpg -O- | sudo tee /etc/apt/keyrings/packages.mozilla.org.asc > /dev/null
echo "deb [signed-by=/etc/apt/keyrings/packages.mozilla.org.asc] https://packages.mozilla.org/apt mozilla main" | sudo tee /etc/apt/sources.list.d/mozilla.list > /dev/null
printf 'Package: *\nPin: origin packages.mozilla.org\nPin-Priority: 1000\n' | sudo tee /etc/apt/preferences.d/mozilla > /dev/null
sudo apt-get update
sudo apt-get install -y firefox

echo "---- Setup complete ----"
git --version
gh --version | head -n 1
node --version
python3 --version