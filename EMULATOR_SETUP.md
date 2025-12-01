# Android Emulator Setup Guide

## Problem
The Android emulator requires hardware acceleration (KVM) to run on Linux. Your system currently doesn't have virtualization enabled.

## Solution Options

### Option 1: Enable Virtualization in BIOS (Recommended)

1. **Restart your computer**
2. **Enter BIOS/UEFI settings** during boot:
   - Common keys: `F2`, `F10`, `F12`, `Del`, or `Esc`
   - Look for message like "Press [KEY] to enter Setup"
3. **Find virtualization settings** (may be under different names):
   - Intel: Look for "Intel Virtualization Technology" or "Intel VT-x"
   - AMD: Look for "AMD-V" or "SVM Mode"
   - Might be under: Advanced → CPU Configuration → Virtualization
4. **Enable it** (set to "Enabled")
5. **Save and exit** (usually F10)
6. **Restart your computer**
7. **Run the setup script**:
   ```bash
   ./setup_emulator.sh
   ```
8. **Log out and log back in** (to apply kvm group membership)
9. **Start the emulator**:
   ```bash
   flutter emulators --launch flutter_emulator
   ```

### Option 2: Use Android Studio (Alternative)

If you prefer a GUI approach:
1. Install Android Studio from https://developer.android.com/studio
2. Open Android Studio → Tools → Device Manager
3. Create a virtual device there
4. Android Studio may provide better error messages and setup guidance

### Option 3: Use a Physical Android Device

1. Enable "Developer Options" on your Android phone
2. Enable "USB Debugging"
3. Connect via USB
4. Run: `flutter devices` (should see your phone)
5. Run: `flutter run` (will install on your phone)

## Quick Check Commands

After enabling virtualization in BIOS and rebooting:

```bash
# Check if KVM is available
ls -la /dev/kvm

# Check if you're in kvm group
groups | grep kvm

# Load KVM modules manually if needed
sudo modprobe kvm
sudo modprobe kvm_intel  # For Intel
# OR
sudo modprobe kvm_amd    # For AMD
```

## Troubleshooting

- **"VT-x is disabled in BIOS"**: Follow Option 1 above
- **"Permission denied"**: Run `sudo chmod 666 /dev/kvm` (temporary) or add yourself to kvm group
- **"Still not working after BIOS change"**: Make sure you rebooted after changing BIOS settings



