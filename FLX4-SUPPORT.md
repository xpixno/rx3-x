# DDJ-FLX4 Controller Support

This document describes the adaptations needed to use the Pioneer DDJ-FLX4 controller with the RX3 on Raspberry Pi project, alongside the existing DDJ-FLX6 support.

## Overview

The DDJ-FLX4 is a 2-deck controller (vs FLX6's 4-deck support) with similar but slightly different MIDI protocol and audio routing.

## Key Differences from FLX6

| Aspect | DDJ-FLX6 | DDJ-FLX4 |
|--------|----------|----------|
| Decks | 4 decks | 2 decks |
| Audio channels | 4 channels (master 1/2 + headphones 3/4) | 2 channels (stereo master + cue) |
| ALSA card name | `DDJFLX6` | `DDJFLX4` |
| MIDI protocol | Specific FLX6 mappings | Specific FLX4 mappings |
| Device detection | `DDJ-FLX6` in amidi output | `DDJ-FLX4` in amidi output |

## Files Added/Modified

### New Files

1. **flx4-rx3.py** - MIDI bridge script adapted from flx6-rx3.py
   - Changed device name detection from `DDJ-FLX6` to `DDJ-FLX4`
   - Updated default MIDI XML path to `Pioneer-DDJ-FLX4.midi.xml`
   - Preserved jog wheel resolution (7200 pulses/revolution, similar to FLX6)
   - All control bindings adapt to FLX4-specific MIDI mappings

2. **asound-flx4.conf** - ALSA audio configuration for FLX4
   - Configured for 2-channel stereo output (vs FLX6's 4 channels)
   - Uses `hw:CARD=DDJFLX4,DEV=0` for the hardware device
   - Master and cue share a single stereo stream
   - Simple routing: both master and cue map to stereo channels 0/1

### Modified Files

1. **start-rx3.sh** - Updated to auto-detect controller
   - Uses `amidi -l` to detect connected controller
   - Automatically starts `flx4-rx3.py` if FLX4 detected
   - Automatically starts `flx6-rx3.py` if FLX6 detected
   - Warns if neither controller is found

2. **stop-rx3.sh** - Updated to handle both MIDI bridges
   - Now recognizes both `flx4-rx3.py` and `flx6-rx3.py` processes
   - Properly terminates the active MIDI bridge on shutdown

## Setup Instructions

### 1. Install Mixxx FLX4 Mapping

First, obtain the Mixxx FLX4 MIDI mapping files:
- Download `Pioneer-DDJ-FLX4.midi.xml` from Mixxx repository or Discourse
- Place it in your Mixxx controllers directory (e.g., `~/.mixxx/controllers/`)

The official Mixxx FLX4 mapping is maintained at:
https://github.com/mixxxdj/mixxx/blob/main/res/controllers/Pioneer-DDJ-FLX4.midi.xml

### 2. Configure Audio

For FLX4, use the 2-channel audio configuration:

```sh
# Copy the FLX4 ALSA configuration
sudo cp asound-flx4.conf /etc/asound.conf
# Or set ALSA_CONFIG_PATH at runtime
export ALSA_CONFIG_PATH=/path/to/asound-flx4.conf
```

### 3. Update Paths

The FLX4 bridge script uses the same hardcoded paths as FLX6. You'll need to adapt these for your setup:

- `--mapping`: Path to your FLX4 MIDI XML (default: `/home/pompu_5/.mixxx/controllers/Pioneer-DDJ-FLX4.midi.xml`)
- `--fifo`: Path to RX3 control FIFO (default: `/home/pompu_5/rx3-rootfs/dev/rx3-control`)
- State file: `/home/pompu_5/rx3-midi-jog-state.json`

Modify `flx4-rx3.py` line 199 to change defaults, or pass via command line:
```sh
python3 flx4-rx3.py --mapping /your/path/Pioneer-DDJ-FLX4.midi.xml --fifo /your/path/rx3-control
```

### 4. Start the Runtime

The updated `start-rx3.sh` will auto-detect your controller:

```sh
./start-rx3.sh
```

If FLX4 is connected, it will:
- Start `flx4-rx3.py` MIDI bridge
- Log to `/home/pompu_5/rx3-midi.log`

### 5. Verify MIDI Detection

Check that the controller is detected:
```sh
amidi -l
```

You should see a line containing `DDJ-FLX4`.

## Limitations and Notes

1. **2-Deck Only**: FLX4 is a 2-deck controller. The RX3 software itself supports 4 decks, but you can only control decks 1 and 2 via the FLX4 hardware.

2. **MIDI Mapping Differences**: The FLX4 has different MIDI note/CC assignments than FLX6. Ensure you're using the correct Mixxx FLX4 mapping XML.

3. **Audio Channels**: FLX4 outputs 2 channels (stereo) instead of 4. The `asound-flx4.conf` routes both master and cue to the same stereo pair. This may not provide independent cue/master mixing like FLX6.

4. **Jog Wheel Resolution**: The FLX4 jog wheel resolution is assumed to be similar to FLX6 (7200 pulses/revolution). If this differs, the `pulse()` function in `flx4-rx3.py` may need adjustment.

5. **Untested on Real Hardware**: This adaptation is based on MIDI protocol documentation and Mixxx mappings. It has not been tested on actual FLX4 hardware. You may need to debug and adjust MIDI bindings.

6. **LED Feedback**: Like the FLX6 version, LED feedback from RX3 to the controller is not implemented. The controller will not light up to reflect software state.

## Troubleshooting

### Controller Not Detected

If `start-rx3.sh` reports no controller detected:
```sh
amidi -l
```
Verify the FLX4 appears in the list. If not, check USB connection and try power-cycling the controller.

### MIDI Bridge Fails to Start

Check the log:
```sh
tail -f /home/pompu_5/rx3-midi.log
```

Common issues:
- MIDI XML file not found at expected path
- ALSA permissions issues (user may need to be in `audio` group)
- Conflicting device from another application

### Audio Issues

If audio doesn't play:
```sh
aplay -l
cat /proc/asound/cards
```
Verify `DDJFLX4` appears as an ALSA card. Check that `asound-flx4.conf` is being used.

## Switching Between FLX4 and FLX6

The runtime can detect either controller automatically:
- Connect FLX4 → starts `flx4-rx3.py`
- Connect FLX6 → starts `flx6-rx3.py`

To switch controllers:
1. Run `./stop-rx3.sh`
2. Disconnect old controller, connect new controller
3. Run `./start-rx3.sh`

Note: You may also need to switch the ALSA configuration between `asound.conf` (FLX6) and `asound-flx4.conf` (FLX4) depending on your setup.

## Testing

To test the FLX4 bridge without running the full RX3 player:

```sh
# Dry run (no FIFO writes)
python3 flx4-rx3.py --dry-run

# Replay test file
python3 flx4-rx3.py --replay test-midi-dump.bin --dry-run
```

This will print the native RX3 commands that would be sent for each MIDI message.
