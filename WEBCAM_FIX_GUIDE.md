# Linux Webcam Quality Fix Guide

## The Problem
Linux webcams often look worse than on Windows because:
1. **Auto-exposure/gain** - Linux drivers use aggressive auto-exposure that causes grainy, dark images
2. **Missing optimizations** - Windows drivers have vendor-specific optimizations
3. **Default settings** - v4l2 defaults are often not optimal for video conferencing
4. **Color processing** - Windows does more post-processing automatically

## Quick Fix (Run This First)

```bash
chmod +x fix_webcam.sh
./fix_webcam.sh
```

Then test with: `guvcview` or your video conferencing app

## Understanding the Key Settings

### Most Important Settings:

1. **exposure_auto=1** (Manual mode)
   - Auto-exposure is the #1 cause of poor quality on Linux
   - Manual mode prevents constant brightness adjustments

2. **exposure_absolute=156**
   - Controls brightness (range: 3-2047, typical: 100-200)
   - Adjust based on your lighting (darker room = higher value)

3. **gain_automatic=0** (Disable auto-gain)
   - Auto-gain causes grainy/noisy images
   - Manual gain gives cleaner image

4. **white_balance_automatic=0**
   - Auto white balance can make colors look weird
   - Manual setting gives consistent colors

## Fine-Tuning Your Webcam

### Step 1: Find your device
```bash
v4l2-ctl --list-devices
```
Usually `/dev/video0`, but might be different if you have multiple cameras

### Step 2: Check current settings
```bash
v4l2-ctl -d /dev/video0 --list-ctrls
```

### Step 3: Adjust settings for your lighting

**For bright rooms (office/daylight):**
```bash
v4l2-ctl -d /dev/video0 -c exposure_absolute=120
v4l2-ctl -d /dev/video0 -c gain=40
```

**For medium lighting:**
```bash
v4l2-ctl -d /dev/video0 -c exposure_absolute=156
v4l2-ctl -d /dev/video0 -c gain=64
```

**For dim lighting:**
```bash
v4l2-ctl -d /dev/video0 -c exposure_absolute=200
v4l2-ctl -d /dev/video0 -c gain=90
```

### Step 4: Adjust white balance for your lighting type

**Daylight/Bright indoor:**
```bash
v4l2-ctl -d /dev/video0 -c white_balance_temperature=6500
```

**Fluorescent office lighting:**
```bash
v4l2-ctl -d /dev/video0 -c white_balance_temperature=4600
```

**Warm indoor/tungsten:**
```bash
v4l2-ctl -d /dev/video0 -c white_balance_temperature=3200
```

## Making Settings Persistent

### Option 1: Systemd Service (Recommended)
```bash
chmod +x make_persistent.sh
./make_persistent.sh
```

### Option 2: Add to i3 config
Add this to your `~/.config/i3/config`:
```bash
exec_always --no-startup-id /path/to/fix_webcam.sh
```

### Option 3: Add to .bashrc/.zshrc (runs every terminal)
```bash
echo '/path/to/fix_webcam.sh' >> ~/.bashrc
```

## Testing Your Webcam

### Method 1: guvcview (Best for testing)
```bash
guvcview -d /dev/video0
```
Provides real-time preview and control sliders

### Method 2: ffplay
```bash
ffplay -f v4l2 -framerate 30 -video_size 1920x1080 /dev/video0
```

### Method 3: Cheese
```bash
cheese
```

### Method 4: Browser test
Visit: https://webcamtests.com

## Troubleshooting

### "Cannot identify device"
Your device might not be /dev/video0:
```bash
ls -la /dev/video*
v4l2-ctl --list-devices
```

### Settings don't stick after reboot
Use the `make_persistent.sh` script to create a systemd service

### "VIDIOC_S_CTRL: Invalid argument"
Your camera doesn't support that control. Check available controls:
```bash
v4l2-ctl -d /dev/video0 --list-ctrls-menus
```

### Still looks bad
Try different exposure values:
```bash
for i in 80 100 120 156 180 200; do
    v4l2-ctl -d /dev/video0 -c exposure_absolute=$i
    echo "Exposure: $i - Check your webcam now"
    sleep 3
done
```

### Works in guvcview but not in browser/apps
Some apps (Chrome, Firefox) may override settings. Install browser extensions:
- Chrome: "Webcam Settings" extension
- Firefox: about:config → media.getusermedia.camera.control
- Or use OBS Virtual Camera with pre-configured settings

## Advanced: Per-Application Settings

For Zoom/Meet/Teams, you can create wrapper scripts:

```bash
#!/bin/bash
# zoom-wrapper.sh
/path/to/fix_webcam.sh
zoom "$@"
```

## Additional Improvements

### 1. Install better camera firmware (for some webcams)
```bash
sudo apt install linux-firmware
```

### 2. Disable JPEG compression (if supported)
```bash
v4l2-ctl -d /dev/video0 --set-fmt-video=width=1920,height=1080,pixelformat=YUYV
```

### 3. Use higher resolution
```bash
v4l2-ctl -d /dev/video0 --set-fmt-video=width=1920,height=1080
```

### 4. Increase FPS (if supported)
```bash
v4l2-ctl -d /dev/video0 --set-parm=30
```

## Quick Reference Card

```bash
# Essential commands
v4l2-ctl --list-devices              # Find your camera
v4l2-ctl -d /dev/video0 --all        # Show all info
v4l2-ctl -d /dev/video0 --list-ctrls # Show adjustable settings

# Core quality fixes
v4l2-ctl -d /dev/video0 -c exposure_auto=1
v4l2-ctl -d /dev/video0 -c exposure_absolute=156
v4l2-ctl -d /dev/video0 -c gain_automatic=0
v4l2-ctl -d /dev/video0 -c gain=64
v4l2-ctl -d /dev/video0 -c white_balance_automatic=0
v4l2-ctl -d /dev/video0 -c white_balance_temperature=4600

# Reset to auto (if you want to undo)
v4l2-ctl -d /dev/video0 -c exposure_auto=3
v4l2-ctl -d /dev/video0 -c gain_automatic=1
v4l2-ctl -d /dev/video0 -c white_balance_automatic=1
```

## What Each Setting Does

| Setting | What it does | Recommended Value |
|---------|-------------|-------------------|
| exposure_auto | 1=manual, 3=auto | 1 (manual) |
| exposure_absolute | Brightness (3-2047) | 120-200 |
| gain_automatic | 0=manual, 1=auto | 0 (manual) |
| gain | Amplification (0-255) | 40-90 |
| white_balance_automatic | Color temp auto | 0 (manual) |
| white_balance_temperature | Color temp (K) | 4600 |
| brightness | Overall brightness | 128 |
| contrast | Contrast level | 128 |
| saturation | Color intensity | 128 |
| sharpness | Edge sharpness | 128 |

## Notes

- These settings are applied per device, not per application
- Some video conferencing apps (Zoom) may override these settings
- For best results, set good lighting in your room first
- The settings that matter most: exposure_auto=1, gain_automatic=0
- Experiment with exposure_absolute for your specific lighting

Good luck! Your webcam should now look much better on Linux.
