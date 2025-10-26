#!/bin/bash

# Webcam Quality Fix Script for Linux
# This script optimizes v4l2 settings to improve webcam quality

echo "=== Webcam Quality Fix for Linux ==="
echo ""

# Check if v4l-utils is installed
if ! command -v v4l2-ctl &> /dev/null; then
    echo "Installing v4l-utils..."
    sudo apt update
    sudo apt install -y v4l-utils guvcview
fi

# List available video devices
echo "Available video devices:"
v4l2-ctl --list-devices
echo ""

# Prompt for device selection (default to /dev/video0)
read -p "Enter your webcam device path [/dev/video0]: " DEVICE
DEVICE=${DEVICE:-/dev/video0}

echo ""
echo "=== Current Settings for $DEVICE ==="
v4l2-ctl -d $DEVICE --all
echo ""

# Apply optimized settings
echo "=== Applying Optimized Settings ==="

# Disable auto-exposure (this often makes webcams look worse on Linux)
v4l2-ctl -d $DEVICE -c exposure_auto=1
echo "✓ Set exposure to manual mode"

# Set exposure time (adjust this value based on your lighting - higher = brighter)
v4l2-ctl -d $DEVICE -c exposure_absolute=156
echo "✓ Set exposure time"

# Disable auto white balance
v4l2-ctl -d $DEVICE -c white_balance_automatic=0
echo "✓ Disabled auto white balance"

# Set white balance temperature (adjust based on your lighting)
v4l2-ctl -d $DEVICE -c white_balance_temperature=4600
echo "✓ Set white balance temperature"

# Set brightness
v4l2-ctl -d $DEVICE -c brightness=128
echo "✓ Set brightness"

# Set contrast
v4l2-ctl -d $DEVICE -c contrast=128
echo "✓ Set contrast"

# Set saturation
v4l2-ctl -d $DEVICE -c saturation=128
echo "✓ Set saturation"

# Set sharpness
v4l2-ctl -d $DEVICE -c sharpness=128
echo "✓ Set sharpness"

# Disable auto gain (this is key for better quality)
v4l2-ctl -d $DEVICE -c gain_automatic=0
echo "✓ Disabled auto gain"

# Set gain manually
v4l2-ctl -d $DEVICE -c gain=64
echo "✓ Set gain"

# Disable backlight compensation if available
v4l2-ctl -d $DEVICE -c backlight_compensation=0 2>/dev/null && echo "✓ Disabled backlight compensation"

# Disable power line frequency filter (50Hz/60Hz) if it's causing issues
v4l2-ctl -d $DEVICE -c power_line_frequency=0 2>/dev/null && echo "✓ Disabled power line frequency filter"

echo ""
echo "=== Settings Applied Successfully! ==="
echo ""
echo "Test your webcam with: guvcview -d $DEVICE"
echo ""
echo "To make these settings permanent, add this script to your startup applications"
echo "or create a udev rule."
echo ""
echo "=== Current Optimized Settings ==="
v4l2-ctl -d $DEVICE --list-ctrls
