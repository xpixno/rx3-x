#!/bin/bash
# Quick setup script to configure FLX4 templates with your username
# Run this on the Raspberry Pi after copying the files

echo "=== RX3 FLX4 Setup Script ==="
echo ""

# Get current username
CURRENT_USER=$(whoami)
CURRENT_HOME="/home/$CURRENT_USER"

echo "Detected user: $CURRENT_USER"
echo "Home directory: $CURRENT_HOME"
echo ""

# Confirm
read -p "Use these settings? (y/n) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Setup cancelled."
    exit 1
fi

echo ""
echo "Configuring templates..."

# Configure flx4-rx3-template.py
sed -i "s|/home/YOUR_USERNAME|$CURRENT_HOME|g" flx4-rx3-template.py
mv flx4-rx3-template.py flx4-rx3.py
echo "✓ Configured flx4-rx3.py"

# Configure start-rx3-template.sh
sed -i "s|/home/YOUR_USERNAME|$CURRENT_HOME|g" start-rx3-template.sh
sed -i "s|YOUR_TOUCH_DEVICE_PATH|platform-1f00080000.i2c-event|g" start-rx3-template.sh  # Default, user should verify
mv start-rx3-template.sh start-rx3.sh
echo "✓ Configured start-rx3.sh"

# Configure stop-rx3-template.sh
sed -i "s|/home/YOUR_USERNAME|$CURRENT_HOME|g" stop-rx3-template.sh
mv stop-rx3-template.sh stop-rx3.sh
echo "✓ Configured stop-rx3.sh"

# Make scripts executable
chmod +x flx4-rx3.py start-rx3.sh stop-rx3.sh
echo "✓ Made scripts executable"

echo ""
echo "=== Setup Complete ==="
echo ""
echo "Next steps:"
echo "1. Download Mixxx FLX4 mapping:"
echo "   mkdir -p ~/.mixxx/controllers"
echo "   wget -O ~/.mixxx/controllers/Pioneer-DDJ-FLX4.midi.xml https://raw.githubusercontent.com/mixxxdj/mixxx/main/res/controllers/Pioneer-DDJ-FLX4.midi.xml"
echo ""
echo "2. Verify your touchscreen device path:"
echo "   ls -l /dev/input/by-path/"
echo "   Update start-rx3.sh if needed (line ~33)"
echo ""
echo "3. Copy asound-flx4.conf to your ALSA config:"
echo "   sudo cp asound-flx4.conf /etc/asound.conf"
echo "   (or set ALSA_CONFIG_PATH at runtime)"
echo ""
echo "4. Start the runtime:"
echo "   ./start-rx3.sh"
