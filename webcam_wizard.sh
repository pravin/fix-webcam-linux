#!/bin/bash

# Interactive Webcam Tuning Wizard
# Helps you find the best settings for your lighting conditions

echo "╔═══════════════════════════════════════════════════════╗"
echo "║     Linux Webcam Quality Tuning Wizard               ║"
echo "╚═══════════════════════════════════════════════════════╝"
echo ""

# Check for required tools
if ! command -v v4l2-ctl &> /dev/null; then
    echo "❌ v4l2-ctl not found. Installing..."
    sudo apt update && sudo apt install -y v4l-utils guvcview
fi

if ! command -v guvcview &> /dev/null; then
    echo "Installing guvcview for live preview..."
    sudo apt install -y guvcview
fi

# Detect video devices
echo "🎥 Detecting video devices..."
devices=($(v4l2-ctl --list-devices 2>/dev/null | grep -E '/dev/video[0-9]+' | sort -u))

if [ ${#devices[@]} -eq 0 ]; then
    echo "❌ No video devices found!"
    exit 1
fi

echo ""
echo "Found ${#devices[@]} device(s):"
for i in "${!devices[@]}"; do
    echo "  [$i] ${devices[$i]}"
done
echo ""

# Device selection
if [ ${#devices[@]} -eq 1 ]; then
    DEVICE="${devices[0]}"
    echo "Using device: $DEVICE"
else
    read -p "Select device [0]: " device_idx
    device_idx=${device_idx:-0}
    DEVICE="${devices[$device_idx]}"
    echo "Using device: $DEVICE"
fi

echo ""

# Check camera capabilities
echo "📋 Camera capabilities:"
cam_info=$(v4l2-ctl -d $DEVICE --all 2>/dev/null)
echo "$cam_info" | grep -E "Driver|Card|Bus info"
echo ""

# Lighting condition questionnaire
echo "💡 What's your lighting situation?"
echo "  1) Bright room (office/daylight)"
echo "  2) Medium lighting (normal indoor)"
echo "  3) Dim lighting (evening/low light)"
echo ""
read -p "Select [2]: " lighting
lighting=${lighting:-2}

# Set base values based on lighting
case $lighting in
    1)
        EXPOSURE=120
        GAIN=40
        echo "✓ Optimizing for bright lighting"
        ;;
    3)
        EXPOSURE=200
        GAIN=90
        echo "✓ Optimizing for dim lighting"
        ;;
    *)
        EXPOSURE=156
        GAIN=64
        echo "✓ Optimizing for medium lighting"
        ;;
esac

echo ""
echo "🎨 What type of lighting do you have?"
echo "  1) Daylight/Natural light (6500K)"
echo "  2) Office/Fluorescent (4600K)"
echo "  3) Warm/Tungsten bulbs (3200K)"
echo ""
read -p "Select [2]: " light_type
light_type=${light_type:-2}

case $light_type in
    1)
        WB=6500
        ;;
    3)
        WB=3200
        ;;
    *)
        WB=4600
        ;;
esac

echo ""
echo "🔧 Applying initial settings..."

# Apply core fixes
v4l2-ctl -d $DEVICE -c exposure_auto=1 2>/dev/null && echo "  ✓ Manual exposure mode"
v4l2-ctl -d $DEVICE -c exposure_absolute=$EXPOSURE 2>/dev/null && echo "  ✓ Exposure: $EXPOSURE"
v4l2-ctl -d $DEVICE -c gain_automatic=0 2>/dev/null && echo "  ✓ Manual gain mode"
v4l2-ctl -d $DEVICE -c gain=$GAIN 2>/dev/null && echo "  ✓ Gain: $GAIN"
v4l2-ctl -d $DEVICE -c white_balance_automatic=0 2>/dev/null && echo "  ✓ Manual white balance"
v4l2-ctl -d $DEVICE -c white_balance_temperature=$WB 2>/dev/null && echo "  ✓ White balance: ${WB}K"

# Standard settings
v4l2-ctl -d $DEVICE -c brightness=128 2>/dev/null && echo "  ✓ Brightness: 128"
v4l2-ctl -d $DEVICE -c contrast=128 2>/dev/null && echo "  ✓ Contrast: 128"
v4l2-ctl -d $DEVICE -c saturation=128 2>/dev/null && echo "  ✓ Saturation: 128"
v4l2-ctl -d $DEVICE -c sharpness=128 2>/dev/null && echo "  ✓ Sharpness: 128"

# Disable problematic features
v4l2-ctl -d $DEVICE -c backlight_compensation=0 2>/dev/null && echo "  ✓ Backlight compensation: off"
v4l2-ctl -d $DEVICE -c power_line_frequency=0 2>/dev/null && echo "  ✓ Power line frequency: off"

echo ""
echo "✅ Initial settings applied!"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "🔴 Opening live preview in 3 seconds..."
echo "   Position yourself in front of the camera."
sleep 3

# Launch guvcview in background for live preview
guvcview -d $DEVICE &
GUVCVIEW_PID=$!

sleep 2

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "                    FINE-TUNING MENU"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

while true; do
    echo "Current settings:"
    echo "  Exposure: $EXPOSURE | Gain: $GAIN | White Balance: ${WB}K"
    echo ""
    echo "What would you like to adjust?"
    echo "  1) Make brighter (increase exposure)"
    echo "  2) Make darker (decrease exposure)"
    echo "  3) Increase gain (more light, but noisier)"
    echo "  4) Decrease gain (less noise, but darker)"
    echo "  5) Adjust white balance (warmer/cooler)"
    echo "  6) Reset to auto (see comparison)"
    echo "  7) Save current settings"
    echo "  8) Done - I'm happy with this!"
    echo ""
    read -p "Select option [8]: " choice
    choice=${choice:-8}
    
    case $choice in
        1)
            EXPOSURE=$((EXPOSURE + 20))
            v4l2-ctl -d $DEVICE -c exposure_absolute=$EXPOSURE
            echo "✓ Increased exposure to $EXPOSURE"
            ;;
        2)
            EXPOSURE=$((EXPOSURE - 20))
            v4l2-ctl -d $DEVICE -c exposure_absolute=$EXPOSURE
            echo "✓ Decreased exposure to $EXPOSURE"
            ;;
        3)
            GAIN=$((GAIN + 15))
            v4l2-ctl -d $DEVICE -c gain=$GAIN
            echo "✓ Increased gain to $GAIN"
            ;;
        4)
            GAIN=$((GAIN - 15))
            v4l2-ctl -d $DEVICE -c gain=$GAIN
            echo "✓ Decreased gain to $GAIN"
            ;;
        5)
            echo "  1) Cooler/Daylight (6500K)"
            echo "  2) Neutral (4600K)"
            echo "  3) Warmer/Tungsten (3200K)"
            read -p "Select: " wb_choice
            case $wb_choice in
                1) WB=6500 ;;
                3) WB=3200 ;;
                *) WB=4600 ;;
            esac
            v4l2-ctl -d $DEVICE -c white_balance_temperature=$WB
            echo "✓ Set white balance to ${WB}K"
            ;;
        6)
            echo "⚠️  Switching to auto mode for 5 seconds (for comparison)..."
            v4l2-ctl -d $DEVICE -c exposure_auto=3
            v4l2-ctl -d $DEVICE -c gain_automatic=1
            sleep 5
            echo "↩️  Reverting to manual mode..."
            v4l2-ctl -d $DEVICE -c exposure_auto=1
            v4l2-ctl -d $DEVICE -c exposure_absolute=$EXPOSURE
            v4l2-ctl -d $DEVICE -c gain_automatic=0
            v4l2-ctl -d $DEVICE -c gain=$GAIN
            echo "✓ Back to manual settings"
            ;;
        7)
            echo ""
            echo "💾 Saving current settings..."
            cat > /tmp/my_webcam_settings.sh << EOF
#!/bin/bash
# My optimal webcam settings
v4l2-ctl -d $DEVICE -c exposure_auto=1
v4l2-ctl -d $DEVICE -c exposure_absolute=$EXPOSURE
v4l2-ctl -d $DEVICE -c gain_automatic=0
v4l2-ctl -d $DEVICE -c gain=$GAIN
v4l2-ctl -d $DEVICE -c white_balance_automatic=0
v4l2-ctl -d $DEVICE -c white_balance_temperature=$WB
v4l2-ctl -d $DEVICE -c brightness=128
v4l2-ctl -d $DEVICE -c contrast=128
v4l2-ctl -d $DEVICE -c saturation=128
v4l2-ctl -d $DEVICE -c sharpness=128
v4l2-ctl -d $DEVICE -c backlight_compensation=0 2>/dev/null
v4l2-ctl -d $DEVICE -c power_line_frequency=0 2>/dev/null
EOF
            chmod +x /tmp/my_webcam_settings.sh
            echo "✓ Saved to: /tmp/my_webcam_settings.sh"
            echo "  You can move this to ~/bin/ and add to startup"
            ;;
        8)
            break
            ;;
        *)
            echo "Invalid option"
            ;;
    esac
    echo ""
done

# Cleanup
kill $GUVCVIEW_PID 2>/dev/null

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "                    FINAL SETTINGS"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "Device: $DEVICE"
echo "Exposure: $EXPOSURE"
echo "Gain: $GAIN"
echo "White Balance: ${WB}K"
echo ""
echo "✅ Your webcam should look much better now!"
echo ""
echo "📝 To make these settings permanent:"
echo "   1. Run: ./make_persistent.sh"
echo "   2. Or add to i3 config: exec_always --no-startup-id $HOME/my_webcam_settings.sh"
echo ""
echo "💡 Pro tip: Different lighting conditions may need different settings."
echo "   Save multiple profiles for different times of day!"
echo ""
