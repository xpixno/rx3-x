#!/bin/sh
# ============================================================================
# USER CONFIGURATION - Replace these with your actual paths
# ============================================================================
USER_HOME="/home/YOUR_USERNAME"
RX3_ROOTFS="${USER_HOME}/rx3-rootfs"
CONTROLLER_SCRIPT="${USER_HOME}/flx4-rx3.py"  # or flx6-rx3.py
# ============================================================================

set -eu
cd "${USER_HOME}"
exec 9>"${USER_HOME}/.rx3-runtime.lock"
flock -x 9
new_player=0
if ! pgrep -x rbp-pi >/dev/null; then
new_player=1
# Recreate volatile device/library mounts after a reboot.
python3 "${USER_HOME}/prepare-runtime.py"
# Allocate the shared completed-frame file before launching either process.
truncate -s 8196096 "${RX3_ROOTFS}/dev/rx3-present-frame"
# Reset the touchscreen's displayed controls to match firmware startup defaults.
python3 - <<'PY_STATE'
import os,struct
with os.fdopen(os.open('${RX3_ROOTFS}/dev/rx3-ui-state',os.O_RDWR|os.O_CREAT,0o600),'r+b') as f:
    f.write(struct.pack('<I6fII',0x52583332,1,.6,0,1,.5,.5,0,1))
PY_STATE
nohup sudo -n chroot --userspec=1000:44 --groups=29,44,995,991 "${RX3_ROOTFS}" /bin/busybox env LD_PRELOAD=/lib/fbshim.so /root/pdj/rbp-pi -a > "${USER_HOME}/rx3-player.log" 2>&1 < /dev/null 9>&- &
fi
if ! pgrep -x rx3-fb-present >/dev/null; then
 nohup "${USER_HOME}/rx3-fb-present" "${RX3_ROOTFS}/dev/fb0" --fullscreen --coherent > "${USER_HOME}/rx3-present.log" 2>&1 < /dev/null 9>&- &
fi
# Update this touch device path to match your Pi's touchscreen
if ! pgrep -f "^${USER_HOME}/rx3-touch-bridge /dev/input/" >/dev/null; then
 nohup "${USER_HOME}/rx3-touch-bridge /dev/input/by-path/YOUR_TOUCH_DEVICE_PATH" "${RX3_ROOTFS}/dev/tsc2007_2-0048" --fullscreen > "${USER_HOME}/rx3-touch.log" 2>&1 < /dev/null 9>&- &
fi
# Detect which controller is connected (FLX4 or FLX6)
CONTROLLER=""
if amidi -l 2>/dev/null | grep -q 'DDJ-FLX4'; then
  CONTROLLER="flx4"
elif amidi -l 2>/dev/null | grep -q 'DDJ-FLX6'; then
  CONTROLLER="flx6"
fi

if [ -n "$CONTROLLER" ]; then
  if ! pgrep -f "^python3 (${USER_HOME}/)?${CONTROLLER}-rx3.py$" >/dev/null; then
    nohup python3 "${USER_HOME}/${CONTROLLER}-rx3.py" > "${USER_HOME}/rx3-midi.log" 2>&1 < /dev/null 9>&- &
    echo "Started ${CONTROLLER}-rx3.py MIDI bridge"
  fi
else
  echo "Warning: No DDJ-FLX4 or DDJ-FLX6 controller detected via MIDI"
fi
if [ "$new_player" = 0 ]; then
 echo 'RX3 already running; checked display, touch, and MIDI helpers.'
 exit 0
fi
# Storage workers initialize after the display; report the existing read-only USB.
sleep 10
if pgrep -x rbp-pi >/dev/null && mountpoint -q "${RX3_ROOTFS}/media/usb1/sda1"; then
 python3 "${USER_HOME}/pi-control.py" mount
fi
if pgrep -x rbp-pi >/dev/null && mountpoint -q "${RX3_ROOTFS}/media/usb2/sdb1/Contents"; then
 python3 - <<'PY_USB2'
import os
f=os.open('${RX3_ROOTFS}/proc/udev_usb2',os.O_RDWR|os.O_NONBLOCK)
os.write(f,b'mount /media/usb2/sdb1')
os.close(f)
PY_USB2
fi
