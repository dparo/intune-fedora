#!/usr/bin/env bash
# -*- coding: utf-8 -*-

set -eou pipefail

RHEL_VER=10
sudo dnf install \
  "https://packages.microsoft.com/rhel/$RHEL_VER/prod/Packages/i/intune-portal-1.2610.8-1.el${RHEL_VER}.x86_64.rpm" \
  "https://packages.microsoft.com/rhel/$RHEL_VER/prod/Packages/m/microsoft-identity-broker-3.0.2-1.el${RHEL_VER}.x86_64.rpm"


# NOTE(d.paro): Not needed. This stuff is automatically enabled from the installation script in the correct system wants and users wants target
# sudo systemctl enable --now intune-daemon.service
# sudo systemctl enable --now intune-daemon.socket     # Creates /run/intune/daemon.socket
# sudo systemctl enable --now microsoft-identity-device-broker.service
# systemctl enable --user --now microsoft-identity-broker.service # NOTE(d.paro): microsoft-identity-broker version 3.x, the user broker is activated over D-Bus and is no longer a systemd service. Running systemctl status microsoft-identity-broker or systemctl --user status microsoft-identity-broker reports that the unit could not be found.

