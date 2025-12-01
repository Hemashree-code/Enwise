#!/bin/bash
# Android Emulator Setup Script
# This script helps set up KVM for Android emulator

echo "=== Android Emulator KVM Setup ==="
echo ""

# Check if running as root
if [ "$EUID" -eq 0 ]; then 
   echo "Please do not run this script as root/sudo"
   exit 1
fi

# Check CPU virtualization support
if grep -q vmx /proc/cpuinfo; then
    echo "✓ Intel CPU detected with virtualization support"
    KVM_MODULE="kvm_intel"
elif grep -q svm /proc/cpuinfo; then
    echo "✓ AMD CPU detected with virtualization support"
    KVM_MODULE="kvm_amd"
else
    echo "✗ ERROR: CPU virtualization extensions (VT-x/AMD-V) not detected!"
    echo ""
    echo "This usually means:"
    echo "1. Virtualization is disabled in BIOS/UEFI settings"
    echo "2. You need to enable 'Intel VT-x' or 'AMD-V' in your BIOS"
    echo ""
    echo "To enable:"
    echo "- Restart your computer"
    echo "- Enter BIOS/UEFI (usually F2, F10, F12, or Del during boot)"
    echo "- Look for 'Virtualization Technology', 'Intel VT-x', 'AMD-V', or 'SVM'"
    echo "- Enable it and save/exit"
    echo "- Restart again"
    exit 1
fi

echo ""
echo "Loading KVM kernel modules..."
sudo modprobe kvm
sudo modprobe $KVM_MODULE

if [ $? -eq 0 ]; then
    echo "✓ KVM modules loaded successfully"
else
    echo "✗ Failed to load KVM modules"
    exit 1
fi

# Check if /dev/kvm exists
if [ -e /dev/kvm ]; then
    echo "✓ /dev/kvm device found"
    
    # Check permissions
    if [ -r /dev/kvm ] && [ -w /dev/kvm ]; then
        echo "✓ /dev/kvm is readable and writable"
    else
        echo "Setting up /dev/kvm permissions..."
        sudo chmod 666 /dev/kvm
    fi
    
    # Add user to kvm group
    echo ""
    echo "Adding user to kvm group..."
    sudo usermod -aG kvm $USER
    echo "✓ Added $USER to kvm group"
    echo ""
    echo "IMPORTANT: You need to log out and log back in for group changes to take effect!"
    echo ""
    
else
    echo "✗ /dev/kvm device not found"
    echo "This may require a reboot after enabling virtualization in BIOS"
    exit 1
fi

echo ""
echo "=== Setup Complete ==="
echo ""
echo "Next steps:"
echo "1. Log out and log back in (to apply kvm group membership)"
echo "2. Or run: newgrp kvm"
echo "3. Then start emulator: flutter emulators --launch flutter_emulator"
echo ""



