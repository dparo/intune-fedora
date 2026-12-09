#!/usr/bin/env bash

rm -rf ~/.Microsoft ~/.cache/intune-portal ~/.config/intune

# Official microsoft device registration cleanup function
dsreg --cleanup
