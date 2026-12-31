# FLX4 Quick Install Guide

This guide shows how to quickly install and configure the FLX4 controller support using the template files.

## Method 1: Automated Setup (Recommended)

Copy these files to your Raspberry Pi:
- `flx4-rx3-template.py`
- `start-rx3-template.sh`
- `stop-rx3-template.sh`
- `setup-flx4.sh`
- `asound-flx4.conf`

Then on the Pi:

```sh
cd ~/rx3-pi
chmod +x setup-flx4.sh
./setup-flx4.sh
```

The script will:
- Detect your username
- Replace all `YOUR_USERNAME` placeholders with your actual home directory
- Rename templates to the actual script names
- Make scripts executable

Follow the on-screen instructions for remaining steps.

## Method 2: Manual Setup

If you prefer manual configuration:

### 1. Copy Files to Pi

```sh
# From Windows or another machine
scp flx4-rx3-template.py pi@your-pi-ip:~/rx3-pi/
scp start-rx3-template.sh pi@your-pi-ip:~/rx3-pi/
scp stop-rx3-template.sh pi@your-pi-ip:~/rx3-pi/
scp asound-flx4.conf pi@your-pi-ip:~/rx3-pi/
```

### 2. Replace Placeholders

On the Pi, replace `YOUR_USERNAME` with your actual username:

```sh
cd ~/rx3-pi

# Get your username
echo $USER

# Replace in all files
sed -i "s|/home/YOUR_USERNAME|/home/$USER|g" flx4-rx3-template.py
sed -i "s|/home/YOUR_USERNAME|/home/$USER|g" start-rx3-template.sh
sed -i "s|/home/YOUR_USERNAME|/home/$USER|g" stop-rx3-template.sh

# Rename to actual script names
mv flx4-rx3-template.py flx4-rx3.py
mv start-rx3-template.sh start-rx3.sh
mv stop-rx3-template.sh stop-rx3.sh

# Make executable
chmod +x flx4-rx3.py start-rx3.sh stop-rx3.sh
```

### 3. Download Mixxx FLX4 Mapping

```sh
mkdir -p ~/.mixxx/controllers
wget -O ~/.mixxx/controllers/Pioneer-DDJ-FLX4.midi.xml https://raw.githubusercontent.com/mixxxdj/mixxx/main/res/controllers/Pioneer-DDJ-FLX4.midi.xml
```

### 4. Configure Touch Device Path

Find your touchscreen device:

```sh
ls -l /dev/input/by-path/
```

Edit `start-rx3.sh` (around line 33) and update the touch device path:

```sh
nano start-rx3.sh
```

Change:
```sh
nohup "${USER_HOME}/rx3-touch-bridge /dev/input/by-path/YOUR_TOUCH_DEVICE_PATH"
```

To your actual device, for example:
```sh
nohup "${USER_HOME}/rx3-touch-bridge /dev/input/by-path/platform-1f00080000.i2c-event"
```

### 5. Configure Audio

```sh
sudo cp asound-flx4.conf /etc/asound.conf
```

Or set per-session:
```sh
export ALSA_CONFIG_PATH=/home/$USER/rx3-pi/asound-flx4.conf
```

### 6. Start the Runtime

```sh
./start-rx3.sh
```

## Verification

Check that everything is running:

```sh
# Check processes
pgrep -a rbp-pi
pgrep -a rx3-fb-present
pgrep -a rx3-touch-bridge
pgrep -a flx4-rx3.py

# Check MIDI detection
amidi -l | grep FLX4

# Check audio
aplay -l | grep DDJFLX4
cat /proc/asound/cards
```

## Troubleshooting

### Controller Not Detected

```sh
amidi -l
```

If DDJ-FLX4 doesn't appear:
- Check USB connection
- Try power-cycling the controller
- Ensure user is in `audio` group: `sudo usermod -a -G audio $USER`

### Scripts Won't Start

Check logs:
```sh
tail -f ~/rx3-midi.log
tail -f ~/rx3-player.log
tail -f ~/rx3-present.log
tail -f ~/rx3-touch.log
```

### Audio Issues

Verify ALSA config:
```sh
cat /etc/asound.conf
# or
echo $ALSA_CONFIG_PATH
```

Test audio:
```sh
speaker-test -t wav -c 2
```

## Switching Back to FLX6

If you want to use FLX6 instead:
1. Connect FLX6 controller
2. Download FLX6 mapping:
   ```sh
   wget -O ~/.mixxx/controllers/Pioneer-DDJ-FLX6.midi.xml https://raw.githubusercontent.com/mixxxdj/mixxx/main/res/controllers/Pioneer-DDJ-FLX6.midi.xml
   ```
3. Use original `asound.conf` (4-channel) instead of `asound-flx4.conf`
4. The start script will auto-detect and use FLX6

## Files Summary

| File | Purpose |
|------|---------|
| `flx4-rx3-template.py` | MIDI bridge template with placeholders |
| `start-rx3-template.sh` | Runtime start script template |
| `stop-rx3-template.sh` | Runtime stop script template |
| `setup-flx4.sh` | Automated setup script |
| `asound-flx4.conf` | ALSA audio config for FLX4 (2-channel) |
| `FLX4-SUPPORT.md` | Full documentation |
| `FLX4-INSTALL.md` | This file |
