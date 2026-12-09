#!/usr/bin/env bash

rm -rf ~/.Microsoft ~/.cache/intune-portal ~/.config/intune

# Official microsoft device registration cleanup function
dsreg --cleanup


# Running as root will also remove
#  - Device certificates and private keys from /etc/microsoft/identity-broker/
#  - System level broker data from /var/lib/microsoft-identity-device-broker
# XXX: Destructive: If the PC is already enrolled in Intune, it will lose association. If rerolled again it will appear as different device in intune platform

# sudo dsreg --cleanup
