#!/bin/bash

sudo dnf install webkit2gtk4.0
sudo dnf install intune-portal-*.rpm msalsdk-dbusclient*.rpm microsoft-identity-broker-*.rpm

systemctl --user enable /lib/systemd/user/intune-agent.timer

if [ ! -f /etc/yum.repos.d/microsoft-edge.repo ]; then
  cat << EOF | sudo tee /etc/yum.repos.d/microsoft-edge.repo
[microsoft-edge]
name=microsoft-edge
baseurl=https://packages.microsoft.com/yumrepos/edge/
enabled=1
gpgcheck=1
gpgkey=https://packages.microsoft.com/keys/microsoft.asc
EOF
fi
sudo dnf install microsoft-edge-beta

echo "You need to restart your machine for changes to apply"

sudo systemctl enable --now intune-daemon.service
sudo systemctl enable --now intune-daemon.socket     # Creates /run/intune/daemon.socket
sudo systemctl enable --now microsoft-identity-device-broker.service
systemctl enable --user --now microsoft-identity-broker.service # NOTE(d.paro): microsoft-identity-broker version 3.x, the user broker is activated over D-Bus and is no longer a systemd service. Running systemctl status microsoft-identity-broker or systemctl --user status microsoft-identity-broker reports that the unit could not be found.
# systemctl enable --user --now intune-agent.timer
# systemctl --user enable intune-agent.timer
