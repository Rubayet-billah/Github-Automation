# ThinkPad T490s — Keyboard Troubleshooting & Fresh Start Guide

A step-by-step guide for troubleshooting unusual keyboard/Fn-key behavior and, if necessary, performing a clean Windows fresh start.

---

## 1. Problem Description

### Observed Symptoms

- Keyboard does not behave normally immediately after opening/starting the laptop.
- It sometimes behaves as if the **Fn key is continuously pressed**.
- Pressing `4` can sometimes cause the screen/display to turn off.
- After some key presses or actions, the keyboard may suddenly start working normally.
- The problem appears to be intermittent.
- Because the keyboard sometimes returns to normal, a software/firmware issue is suspected.

### Important

Do **not** assume this is definitely a Windows problem.

The issue could originate from:

- Windows keyboard/driver configuration
- Lenovo Hotkey/keyboard software
- FnLock configuration
- BIOS/UEFI
- Embedded Controller (EC)
- Keyboard firmware
- Physical keyboard/keyboard connection

The goal of this guide is to identify the cause before unnecessarily replacing hardware or reinstalling Windows.

---

# 2. Troubleshooting Flow

Use this order:

```text
Keyboard problem
      │
      ▼
Test keyboard in BIOS
      │
      ├── Problem exists in BIOS
      │        │
      │        └── Investigate BIOS / EC / firmware / hardware
      │
      └── BIOS works normally
               │
               └── Investigate Windows / drivers / software
                         │
                         ▼
                    EC reset
                         │
                         ▼
                  BIOS/Firmware update
                         │
                         ▼
                  Test keyboard again
                         │
                         ├── Fixed → Done
                         │
                         └── Still broken
                                  │
                                  ▼
                         Clean Windows install
                                  │
                                  ▼
                         Test before installing
                         additional software
```

---

# 3. Step 1 — Test the Keyboard in BIOS

This is the most important diagnostic step.

### Enter BIOS

1. Shut down the ThinkPad.
2. Turn it on.
3. As soon as the Lenovo logo appears, repeatedly press:

```text
F1
```

4. Enter the BIOS/UEFI setup.

### Test the keyboard

Try:

```text
1 2 3 4 5 6 7 8 9 0
F1 F2 F3 F4 F5 F6 F7 F8 F9 F10 F11 F12
Esc
Ctrl
Alt
Fn
Arrow keys
```

Pay particular attention to the `4` key and any behavior that looks like the `Fn` key is being held down.

### Interpretation

#### Case A — Keyboard works normally in BIOS

This makes a Windows/software/driver issue more likely.

Proceed with:

```text
EC reset
→ BIOS/firmware update
→ Windows troubleshooting
```

#### Case B — Keyboard behaves incorrectly in BIOS

Windows is not responsible for the problem.

Investigate:

```text
BIOS
→ Embedded Controller
→ Firmware
→ Keyboard hardware
→ Keyboard connection
```

Do not repeatedly reinstall Windows expecting this to fix the problem.

---

# 4. Step 2 — Embedded Controller / Power Reset

The ThinkPad has an embedded controller responsible for various hardware functions, including power and keyboard-related behavior.

A reset can clear an abnormal controller state.

### Basic power reset

1. Shut down Windows completely.
2. Disconnect the charger.
3. Disconnect USB devices and other peripherals.
4. Hold the **Power button for approximately 30 seconds**.
5. Release the button.
6. Reconnect the charger.
7. Start the laptop.

### Emergency Reset Hole

If the T490s has an **Emergency Reset Hole** on the bottom:

1. Shut down the laptop.
2. Disconnect the charger.
3. Use the appropriate tool/paperclip carefully in the emergency reset hole.
4. Allow the system to remain powered off.
5. Reconnect the charger.
6. Start the laptop.

This does **not** erase Windows or personal files.

---

# 5. Step 3 — Check FnLock

ThinkPads have special Fn-key behavior.

Try:

```text
Fn + Esc
```

This toggles the FnLock state on supported ThinkPads.

Check whether the FnLock indicator on the `Esc` key changes.

Then test:

```text
4
F1
F2
F3
...
F12
```

Again, check whether pressing `4` unexpectedly triggers another function.

---

# 6. Step 4 — Check BIOS Settings

Enter BIOS using:

```text
F1
```

Look for keyboard-related settings under areas such as:

```text
Config
Keyboard/Mouse
```

Check Fn/function-key-related settings.

### Important

Do not randomly change BIOS settings.

If you don't know what a setting does, leave it at its current/default value.

---

# 7. Step 5 — Update BIOS/Firmware

Before reinstalling Windows, make sure the T490s firmware is up to date.

### Identify the machine type

In Windows:

```text
Settings
→ System
→ About
→ System Model
```

T490s models commonly use machine types such as:

```text
20NX
20NY
```

Use Lenovo's official support resources for the exact machine type.

### Prioritize

- BIOS/UEFI
- Embedded-controller-related firmware
- Thunderbolt firmware, if applicable
- Lenovo system firmware/drivers

### Important

During BIOS/firmware updates:

- Keep the charger connected.
- Do not force shutdown.
- Do not close the lid if the update instructions tell you not to.
- Do not interrupt the update.

---

# 8. Step 6 — Back Up Your Data

Before reinstalling Windows, create a proper backup.

### Personal files

Back up:

- Documents
- Desktop
- Downloads
- Pictures
- Videos
- Other important files

### Development files

Because this is a development machine, also check:

- Git repositories
- Local projects
- `.ssh`
- SSH keys
- Git configuration
- VS Code settings
- VS Code extensions
- Node.js projects
- Local databases
- Configuration files
- Important `.env` files
- API keys/secrets that need to be preserved

Do not blindly copy secrets to cloud storage.

Make sure important Git repositories are pushed to the appropriate remote.

---

# 9. Step 7 — Check BitLocker / Device Encryption

Before wiping Windows, check whether encryption is enabled.

Make sure you have access to your:

```text
BitLocker Recovery Key
```

or equivalent recovery information.

This is especially important if you need to access an encrypted drive after reinstalling Windows.

---

# 10. Step 8 — Decide How to Reinstall Windows

There are two main approaches.

## Option A — Reset This PC

Go to:

```text
Settings
→ System
→ Recovery
→ Reset this PC
```

Choose:

```text
Remove everything
```

This is easier but isn't necessarily the cleanest possible installation.

---

## Option B — Clean Windows USB Installation

Recommended if the goal is a genuinely fresh Windows environment.

Create an official Windows installation USB and boot the T490s from it.

This gives you a clean Windows installation without the accumulated software/configuration from the previous installation.

---

# 11. Step 9 — Windows Installation

Boot from the Windows installation USB.

Follow the Windows installation wizard.

When you reach the disk/partition selection screen:

## WARNING

Do **not** blindly delete every partition.

If the SSD contains:

```text
C:
D:
```

and important files are stored on `D:`, deleting all partitions can permanently remove those files.

Before deleting anything, verify exactly which partition contains your data.

### If unsure

Stop at the partition screen and identify the partitions before continuing.

---

# 12. Step 10 — First Boot After Windows Installation

After Windows starts:

### First priority

Run:

```text
Settings
→ Windows Update
→ Check for updates
```

Install available updates.

Restart.

Check again.

Repeat until Windows Update has no important updates remaining.

---

# 13. Step 11 — Install Lenovo Drivers

Install T490s-specific drivers from Lenovo.

Prioritize:

1. Chipset
2. Intel graphics
3. Power management
4. Lenovo Hotkey/keyboard-related software
5. Wi-Fi
6. Bluetooth
7. Audio
8. Touchpad/TrackPoint
9. Thunderbolt
10. Other missing Device Manager drivers

Avoid third-party "driver booster" applications.

---

# 14. Step 12 — Test the Keyboard Before Installing Everything

This step is especially important for diagnosing the original problem.

Do **not** immediately install all development software.

First test the keyboard.

### Test:

```text
Letters
Numbers
Fn
Ctrl
Alt
Esc
F1-F12
Arrow keys
Fn + Esc
```

Also test:

```text
Restart
Shutdown → cold boot
Sleep → wake
Close lid → reopen
```

Pay particular attention to the original problem:

```text
Pressing 4
```

and whether it unexpectedly turns off the display or performs an Fn-style action.

---

# 15. Step 13 — Determine the Result

## Result A — Problem is gone

Likely causes include:

- Windows configuration
- Driver corruption
- Lenovo software
- Previous system configuration

Continue rebuilding the development environment.

---

## Result B — Problem returns after installing Lenovo software

Investigate the specific Lenovo software/driver installed immediately before the problem returned.

---

## Result C — Problem exists immediately after clean Windows installation

Windows itself becomes less likely to be the root cause.

Investigate:

```text
BIOS
→ EC
→ Firmware
→ Keyboard hardware
```

---

## Result D — Problem also exists in BIOS

This is strong evidence that the issue is outside normal Windows software.

Potential causes include:

- Keyboard hardware
- Keyboard cable/connection
- Fn key mechanism
- Keyboard matrix
- Embedded Controller
- Firmware

At this point, hardware inspection/service may be appropriate.

---

# 16. Step 14 — Rebuild the Development Environment

Only after the keyboard has been stable should you reinstall development tools.

Suggested order:

```text
Git
↓
Node.js / package manager
↓
VS Code
↓
Browser
↓
Docker (if required)
↓
SSH configuration
↓
GitHub/GitLab configuration
↓
Projects
↓
Other development tools
```

Install things gradually instead of restoring everything at once.

This makes it much easier to identify software that might reintroduce the keyboard problem.

---

# 17. Final Verification Checklist

After everything is installed:

- [ ] Keyboard works immediately after boot
- [ ] Keyboard works after waking from sleep
- [ ] `Fn` behaves normally
- [ ] `Fn + Esc` works as expected
- [ ] `4` behaves normally
- [ ] F1–F12 behave normally
- [ ] Ctrl/Alt/Windows keys work
- [ ] No unexpected display-off behavior
- [ ] Keyboard works after restart
- [ ] Keyboard works after cold boot
- [ ] Keyboard works after closing/reopening lid
- [ ] BIOS keyboard behavior is normal
- [ ] BIOS is updated
- [ ] Windows is fully updated
- [ ] Lenovo drivers are installed
- [ ] Important files have been restored
- [ ] Development environment is working

---

# Recommended Order for This T490s

For the specific keyboard problem described above, the recommended sequence is:

```text
1. BIOS keyboard test
        ↓
2. EC / power reset
        ↓
3. Check FnLock
        ↓
4. Check BIOS keyboard settings
        ↓
5. Update BIOS / firmware
        ↓
6. Test keyboard
        ↓
7. Back up data
        ↓
8. Clean Windows installation
        ↓
9. Windows Update
        ↓
10. Lenovo drivers
        ↓
11. Keyboard testing
        ↓
12. Reinstall development software gradually
        ↓
13. Final verification
```

## Important conclusion

A Windows reinstall **may** fix the problem if it is caused by Windows, drivers, or Lenovo software.

However, if the same Fn-like behavior occurs **inside BIOS**, a Windows reinstall is unlikely to solve it.

Therefore, the **BIOS keyboard test should be performed before wiping Windows**.
