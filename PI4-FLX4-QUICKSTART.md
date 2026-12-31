# Pi 4 + FLX4 Quick Start Guide

This guide covers setting up the RX3 project on a Raspberry Pi 4 with a DDJ-FLX4 controller.

## Prerequisites

- Raspberry Pi 4 with Raspberry Pi OS (Debian-based)
- DDJ-FLX4 controller
- SSH access to Pi 4 (or direct terminal access)
- Internet connection on Pi 4

## Step 1: Transfer Files to Pi 4

From your Windows machine:

1. Edit `copy-to-pi.bat` and change `YOUR_PI_IP` to your Pi 4's IP address
2. Run `copy-to-pi.bat`

Or manually copy these files to your Pi 4:
- `flx4-rx3-template.py`
- `start-rx3-template.sh`
- `stop-rx3-template.sh`
- `setup-flx4.sh`
- `asound-flx4.conf`
- `PI4-ADAPTATION.md`
- `FLX4-INSTALL.md`

## Step 2: Install Dependencies on Pi 4

SSH into your Pi 4 and run:

```sh
sudo apt update
sudo apt install build-essential pkg-config libdrm-dev libfreetype-dev gcc-arm-linux-gnueabi binutils-arm-linux-gnueabi python3 python3-cryptography unzip libarchive-tools alsa-utils
```

## Step 3: Run Setup Script

```sh
cd ~/rx3-pi
chmod +x setup-flx4.sh
./setup-flx4.sh
```

This will:
- Detect your username
- Replace all placeholders in template files
- Rename templates to actual scripts
- Make scripts executable

## Step 4: Identify Pi 4 Device Paths

```sh
# Display/DRM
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

Note the paths you find - you'll need them in the next step.

## Step 5: Update start-rx3.sh for Pi 4

```sh
nano start-rx3.sh
```

Update these lines based on your Pi 4:

**Line ~5-6 (paths):**
```sh
USER_HOME="/home/your_actual_username"
RX3_ROOTFS="/home/your_actual_username/rx3-rootfs"
```

**Line ~19 (user/group IDs):**
```sh
nohup sudo -n chroot --userspec=YOUR_UID:YOUR_GID --groups=YOUR_GROUPS "${RX3_ROOTFS}" ...
```

Replace with your actual IDs from `id` command.

**Line ~33 (touch device):**
```sh
nohup "${USER_HOME}/rx3-touch-bridge /dev/input/by-path/YOUR_TOUCH_DEVICE_PATH" ...
```

Replace with your actual touch device from step 4.

## Step 6: Download Mixxx FLX4 Mapping

```sh
mkdir -p ~/.mixxx/controllers
wget -O ~/.mixxx/controllers/Pioneer-DDJ-FLX4.midi.xml https://raw.githubusercontent.com/mixxxdj/mixxx/main/res/controllers/Pioneer-DDJ-FLX4.midi.xml
```

## Step 7: Configure Audio

```sh
sudo cp asound-flx4.conf /etc/asound.conf
```

Verify:
```sh
cat /etc/asound.conf
```

## Step 8: Connect FLX4 Controller

Connect the DDJ-FLX4 to your Pi 4 via USB.

Verify detection:
```sh
amidi -l | grep FLX4
aplay -l | grep DDJ
```

## Step 9: Build (if you have prepared rootfs)

If you have a prepared RX3 rootfs:

```sh
cd ~/rx3-pi
sh build.sh /path/to/your/rx3-rootfs
```

**Note:** Building requires a prepared rootfs. The project is not a complete installer - see README.md for details on firmware recovery and rootfs preparation.

## Step 10: Start the Runtime

```sh
cd ~/rx3-pi
./start-rx3.sh
```

You should see output like:
```
Started flx4-rx3.py MIDI bridge
```

## Step 11: Verify Everything is Running

```sh
# Check processes
pgrep -a rbp-pi
pgrep -a rx3-fb-present
pgrep -a rx3-touch-bridge
pgrep -a flx4-rx3.py

# Check logs
tail -f ~/rx3-midi.log
tail -f ~/rx3-player.log
```

## Pi 4 Performance Monitoring

Since Pi 4 has a slower CPU than Pi 5, monitor performance:

```sh
# CPU usage
top -p $(pgrep rbp-pi)

# Temperature
vcgencmd measure_temp

# FPS (from presenter log)
tail -f ~/rx3-present.log
```

If you see lag or low FPS:
- Check temperature (should be < 80°C)
- Ensure proper cooling (heatsink/fan)
- Consider reducing resolution if needed

## Troubleshooting

### Controller Not Detected

```sh
amidi -l
```

If FLX4 doesn't appear:
- Check USB connection
- Power-cycle the controller
- Ensure user is in `audio` group: `sudo usermod -a -G audio $USER`

### Display Not Working

```sh
ls -l /dev/dri/
```

Verify `/dev/dri/card0` exists. If not, check your display configuration.

### Audio Not Working

```sh
aplay -l
cat /proc/asound/cards
```

Verify `DDJFLX4` appears. Test with:
```sh
speaker-test -t wav -c 2
```

### High CPU Usage / Throttling

```sh
vcgencmd measure_temp
vcgencmd measure_clock arm
```

If temperature > 80°C:
- Add heatsink/fan
- Improve ventilation
- Consider underclocking if needed

## Key Differences from Pi 5

| Aspect | Pi 5 | Pi 4 |
|--------|------|------|
| CPU Speed | Faster | Slower (may affect FPS) |
| Device Paths | May differ | Must verify each device |
| Thermal | Better | Needs monitoring |
| Commands | Same | Same |

## Documentation

- `PI4-ADAPTATION.md` - Detailed Pi 4 adaptation guide
- `FLX4-SUPPORT.md` - FLX4 controller documentation
- `FLX4-INSTALL.md` - FLX4 installation details
- `README.md` - Original project documentation

## Stop the Runtime

```sh
cd ~/rx3-pi
./stop-rx3.sh
```

## Next Steps

After successful startup:
1. Test touch controls
2. Test FLX4 MIDI controls
3. Test audio output (headphones and master)
4. Monitor performance over time
5. Adjust settings as needed for Pi 4

## Support

This is a development checkpoint, not a polished installer. You may encounter issues that require debugging. Check the documentation files and logs for guidance.
