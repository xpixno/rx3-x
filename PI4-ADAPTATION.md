# Raspberry Pi 4 Adaptation Guide

This project was developed and tested on Raspberry Pi 5 (4GB). This guide covers the adaptations needed for Raspberry Pi 4.

## Hardware Differences

| Aspect | Pi 5 (tested) | Pi 4 | Impact |
|--------|---------------|------|--------|
| CPU | Cortex-A76 @ 2.4GHz | Cortex-A72 @ 1.5GHz | May affect performance/framerate |
| RAM | Up to 8GB | Up to 8GB | ✅ Compatible |
| Display | DRM/DRI | DRM/DRI | Device paths may differ |
| USB | USB 3.0 | USB 2.0/3.0 | Slower data transfer (minor impact) |
| Architecture | ARM32 compatible | ARM32 compatible | ✅ Compatible |

## Required Adaptations

### 1. Device Paths

You'll need to identify and update these device paths:

#### Display/DRM
```sh
# Check your display devices
ls -l /dev/dri/
cat /proc/asound/cards
```

Common Pi 4 paths:
- `/dev/dri/card0` (usually same as Pi 5)
- But verify with the command above

Update in:
- `drm-present.h`
- `fb-present.c`

#### Touchscreen
```sh
# Find your touchscreen device
ls -l /dev/input/by-path/
```

Update in:
- `start-rx3.sh` (line ~33)
- `touch-bridge.c`

#### Audio
```sh
# Check ALSA devices
aplay -l
cat /proc/asound/cards
```

The ALSA card name should still be `DDJFLX4` or `DDJFLX6` regardless of Pi version.

### 2. Performance Considerations

Pi 4 has a slower CPU than Pi 5. Monitor performance:

```sh
# Check CPU usage
top -p $(pgrep rbp-pi)

# Check presenter FPS (from logs)
tail -f ~/rx3-present.log
```

If you experience lag:
- Reduce framebuffer size in `fb-present.c`
- Lower presentation resolution
- Check for thermal throttling: `vcgencmd measure_temp`

### 3. Linux User/Group IDs

The current scripts use hardcoded user/group IDs:
- Chroot user/group: `1000:44`
- Supplementary groups: `29,44,995,991`

Check your Pi 4's IDs:
```sh
id
groups
```

Update in:
- `start-rx3.sh` (line ~19)
- `prepare-runtime.py`

### 4. Build Dependencies

Pi 4 uses the same Debian/Raspberry Pi OS, so build commands are identical:

```sh
sudo apt update
sudo apt install build-essential pkg-config libdrm-dev libfreetype-dev gcc-arm-linux-gnueabi binutils-arm-linux-gnueabi python3 python3-cryptography unzip libarchive-tools alsa-utils
```

### 5. Cross-Compiler

The ARM32 cross-compiler works the same on Pi 4:
- `gcc-arm-linux-gnueabi` (package name)
- `arm-linux-gnueabi-gcc` (binary name)

## Pi 4 Specific Setup

### Step 1: Copy Files to Pi 4

Use the `copy-to-pi.bat` script I created, but update the IP for your Pi 4.

### Step 2: Run Setup Script

```sh
cd ~/rx3-pi
chmod +x setup-flx4.sh
./setup-flx4.sh
```

### Step 3: Identify Device Paths

```sh
# Display
ls -l /dev/dri/

# Touchscreen
ls -l /dev/input/by-path/

# Audio
aplay -l
cat /proc/asound/cards

# User/Group IDs
id
groups
```

### Step 4: Update Scripts

Edit the template files before running setup, or edit after:

```sh
nano start-rx3.sh
```

Update these lines:
- Line ~5: `USER_HOME="/home/YOUR_USERNAME"` → your actual home
- Line ~6: `RX3_ROOTFS` → your rootfs path
- Line ~33: Touch device path → from step 3
- Line ~19: User/group IDs → from step 3

### Step 5: Configure Audio

For FLX4 on Pi 4:
```sh
sudo cp asound-flx4.conf /etc/asound.conf
```

### Step 6: Build

```sh
# If you have a prepared rootfs
sh build.sh /path/to/your/rx3-rootfs
```

### Step 7: Start

```sh
./start-rx3.sh
```

## Known Pi 4 Considerations

### Thermal Management

Pi 4 can throttle under heavy load. Monitor temperature:

```sh
vcgencmd measure_temp
vcgencmd measure_clock arm
```

If temperature exceeds 80°C, consider:
- Adding a heatsink/fan
- Reducing CPU load (lower resolution, etc.)

### USB Power

Pi 4 has better USB power delivery than earlier models, but ensure:
- Use a quality 5V/3A power supply
- Connect FLX4 directly to Pi 4 USB ports (not through a hub if possible)

### Display Performance

The DRM presenter may run at lower FPS on Pi 4 due to CPU. If performance is poor:
- Check if hardware acceleration is enabled: `vcgencmd get_config l2cache`
- Consider using a lower resolution if needed

## Troubleshooting Pi 4 Issues

### "Device not found" errors

Verify the device exists:
```sh
ls -l /dev/dri/card0
ls -l /dev/input/by-path/platform-*
```

### Slow/choppy display

Check CPU usage and temperature:
```sh
top
vcgencmd measure_temp
```

### Audio not working

Verify ALSA recognizes the controller:
```sh
aplay -l | grep DDJ
cat /proc/asound/cards
```

## Success Criteria

On Pi 4, you should see:
- ✓ Player process running (`rbp-pi`)
- ✓ Display presenter running (~30-60 FPS, may be lower than Pi 5)
- ✓ Touch input working
- ✓ MIDI bridge detecting FLX4
- ✓ Audio output to controller headphones/master

## Notes

- The original developer only tested on Pi 5
- Pi 4 compatibility is expected but not guaranteed
- You may need to experiment with performance settings
- Report any Pi 4-specific issues you discover
