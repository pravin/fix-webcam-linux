#!/bin/bash

# Script to create a persistent webcam configuration
# Run this after you've found the optimal settings with fix_webcam.sh

DEVICE=${1:-/dev/video0}
SERVICE_NAME="webcam-settings"

echo "=== Creating Persistent Webcam Configuration ==="
echo "Device: $DEVICE"
echo ""

# Get current settings
SETTINGS_FILE="/tmp/webcam_settings.txt"
v4l2-ctl -d $DEVICE --list-ctrls | grep -E "brightness|contrast|saturation|sharpness|exposure|gain|white_balance" > $SETTINGS_FILE

echo "Current settings saved to: $SETTINGS_FILE"
echo ""

# Create the script that will apply settings at boot
SCRIPT_PATH="/usr/local/bin/set-webcam-settings.sh"

cat << 'EOF' | sudo tee $SCRIPT_PATH > /dev/null
#!/bin/bash
# Webcam settings - applied at boot

DEVICE=/dev/video0

# Wait for device to be ready
sleep 2

# Apply settings
v4l2-ctl -d $DEVICE -c exposure_auto=1
v4l2-ctl -d $DEVICE -c exposure_absolute=156
v4l2-ctl -d $DEVICE -c white_balance_automatic=0
v4l2-ctl -d $DEVICE -c white_balance_temperature=4600
v4l2-ctl -d $DEVICE -c brightness=128
v4l2-ctl -d $DEVICE -c contrast=128
v4l2-ctl -d $DEVICE -c saturation=128
v4l2-ctl -d $DEVICE -c sharpness=128
v4l2-ctl -d $DEVICE -c gain_automatic=0
v4l2-ctl -d $DEVICE -c gain=64
v4l2-ctl -d $DEVICE -c backlight_compensation=0 2>/dev/null
v4l2-ctl -d $DEVICE -c power_line_frequency=0 2>/dev/null

exit 0
EOF

sudo chmod +x $SCRIPT_PATH
echo "✓ Created script at $SCRIPT_PATH"

# Create systemd service
SERVICE_FILE="/etc/systemd/system/${SERVICE_NAME}.service"

cat << EOF | sudo tee $SERVICE_FILE > /dev/null
[Unit]
Description=Webcam Settings Configuration
After=multi-user.target

[Service]
Type=oneshot
ExecStart=$SCRIPT_PATH
RemainAfterExit=yes

[Install]
WantedBy=multi-user.target
EOF

echo "✓ Created systemd service at $SERVICE_FILE"

# Enable and start the service
sudo systemctl daemon-reload
sudo systemctl enable $SERVICE_NAME.service
sudo systemctl start $SERVICE_NAME.service

echo ""
echo "=== Setup Complete! ==="
echo ""
echo "Your webcam settings will now persist across reboots."
echo ""
echo "To check status: sudo systemctl status $SERVICE_NAME"
echo "To disable: sudo systemctl disable $SERVICE_NAME"
echo ""
echo "Note: You can edit $SCRIPT_PATH to adjust the values"
