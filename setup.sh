#!/bin/bash

set -e

#-----------------------------
# Check for root privileges
#-----------------------------
if [[ $EUID -ne 0 ]]; then
  echo "❌ Please run this script as root (use sudo)"
  exit 1
fi

echo "🔄 Updating system..."
apt update -y

#-----------------------------
# Install required tools
#-----------------------------
apt install -y wget curl gnupg2 ca-certificates software-properties-common dmidecode

#=================================================
# Install Google Chrome
#=================================================
echo "🌐 Installing Google Chrome..."
wget -q https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb
apt install -y ./google-chrome-stable_current_amd64.deb
rm -f google-chrome-stable_current_amd64.deb

#=================================================
# Install AnyDesk
#=================================================
echo "🖥️ Installing AnyDesk..."
curl -fsSL https://keys.anydesk.com/repos/DEB-GPG-KEY | gpg --dearmor -o /usr/share/keyrings/anydesk.gpg
echo "deb [signed-by=/usr/share/keyrings/anydesk.gpg] http://deb.anydesk.com/ all main" \
  > /etc/apt/sources.list.d/anydesk.list
apt update -y
apt install -y anydesk

#=================================================
# Install Visual Studio Code
#=================================================
echo "🧠 Installing VS Code..."
wget -qO- https://packages.microsoft.com/keys/microsoft.asc \
  | gpg --dearmor > /usr/share/keyrings/vscode.gpg

echo "deb [arch=amd64 signed-by=/usr/share/keyrings/vscode.gpg] \
https://packages.microsoft.com/repos/code stable main" \
  > /etc/apt/sources.list.d/vscode.list

apt update -y
apt install -y code

#=================================================
# Change Hostname to Laptop Serial Number
#=================================================
echo "🔧 Changing hostname to laptop serial number..."

SERIAL=$(dmidecode -s system-serial-number | tr -d ' ')

if [[ -z "$SERIAL" || "$SERIAL" == "None" ]]; then
  echo "❌ Unable to fetch serial number"
  exit 1
fi

hostnamectl set-hostname "$SERIAL"

echo "✅ Hostname changed to: $SERIAL"

#=================================================
# Final Message
#=================================================
echo "🎉 Setup completed successfully!"
echo "🔁 Please reboot the system to apply hostname changes."
