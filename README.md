# 🎥 Linux Webcam Quality Fix - Quick Start

Your webcam looks worse on Linux because of aggressive auto-exposure and auto-gain settings. This fix will make it look as good as (or better than) Windows.

## 🚀 FASTEST WAY (Interactive Wizard)

```bash
chmod +x webcam_wizard.sh
./webcam_wizard.sh
```

The wizard will:
- Detect your camera
- Ask about your lighting
- Apply optimal settings
- Show live preview
- Let you fine-tune everything

**This is the easiest way!** Just answer a few questions and adjust until it looks good.

---

## ⚡ QUICK FIX (If You're In a Hurry)

```bash
chmod +x fix_webcam.sh
./fix_webcam.sh
```

This applies optimized settings immediately. Test with `guvcview` or join a video call.

---

## 🔒 MAKE IT PERMANENT

After finding settings you like:

```bash
chmod +x make_persistent.sh
./make_persistent.sh
```

This creates a systemd service so your settings persist across reboots.

---

## 📖 UNDERSTAND WHAT'S HAPPENING

Read: `WEBCAM_FIX_GUIDE.md` - Comprehensive guide explaining everything.

---

## 🎯 THE KEY ISSUE

Linux webcams default to aggressive auto-exposure and auto-gain:
- **Problem**: Camera constantly adjusts brightness → grainy, inconsistent image
- **Solution**: Disable auto mode, set manual values → clean, professional look

The most important settings:
1. `exposure_auto=1` (manual instead of auto)
2. `gain_automatic=0` (manual instead of auto)
3. `exposure_absolute=156` (adjust for your lighting)

---

## 🛠️ MANUAL COMMANDS (For Advanced Users)

If you just want the essential commands:

```bash
# Replace /dev/video0 with your device if different
DEVICE=/dev/video0

# Core fixes (these are the most important)
v4l2-ctl -d $DEVICE -c exposure_auto=1
v4l2-ctl -d $DEVICE -c exposure_absolute=156
v4l2-ctl -d $DEVICE -c gain_automatic=0
v4l2-ctl -d $DEVICE -c gain=64
v4l2-ctl -d $DEVICE -c white_balance_automatic=0
v4l2-ctl -d $DEVICE -c white_balance_temperature=4600

# Test it
guvcview -d $DEVICE
```

**Adjust these values:**
- Bright room: exposure_absolute=120, gain=40
- Medium room: exposure_absolute=156, gain=64
- Dim room: exposure_absolute=200, gain=90

---

## 📋 CHECKLIST

- [ ] Run `webcam_wizard.sh` (easiest)
- [ ] OR run `fix_webcam.sh` (quick)
- [ ] Test in video call
- [ ] Adjust if needed
- [ ] Run `make_persistent.sh` to keep settings

---

## 🐛 TROUBLESHOOTING

**"Cannot identify device"**
```bash
v4l2-ctl --list-devices
# Use the correct /dev/videoX from output
```

**"v4l2-ctl: command not found"**
```bash
sudo apt install v4l-utils guvcview
```

**Settings don't persist after reboot**
- Run `make_persistent.sh`

**Still looks bad**
- Try the interactive wizard: `./webcam_wizard.sh`
- Adjust exposure for your lighting
- Check if you have good lighting (this matters a lot!)

**Works in guvcview but not in browser**
- Some browsers override settings
- Use the wizard to find values, then configure in browser settings
- Or use OBS Virtual Camera

---

## 💡 FOR i3 USERS

Add to your `~/.config/i3/config`:

```bash
exec_always --no-startup-id /path/to/fix_webcam.sh
```

Or after fine-tuning:

```bash
exec_always --no-startup-id /tmp/my_webcam_settings.sh
```

---

## 🎓 WHY THIS WORKS

**Windows vs Linux:**
- Windows: Vendor drivers with optimizations + post-processing
- Linux: Generic v4l2 drivers with aggressive auto settings

**The Fix:**
- Disable auto-exposure (stops constant brightness changes)
- Disable auto-gain (stops grainy noise)
- Set optimal manual values for your lighting
- Result: Clean, consistent, professional image

---

## ⏱️ TIME ESTIMATE

- **Wizard (recommended)**: 5 minutes
- **Quick fix**: 30 seconds
- **Reading full guide**: 15 minutes
- **Fine-tuning manually**: 10-20 minutes

---

## 📞 NEED HELP?

1. Run the wizard: `./webcam_wizard.sh`
2. Read the full guide: `WEBCAM_FIX_GUIDE.md`
3. Check your lighting (seriously, this matters!)

---

Good luck! Your webcam should look much better now. 📹✨
