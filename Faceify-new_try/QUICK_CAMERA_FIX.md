# 🎥 QUICK FIX: Camera Access Issue

## The Problem
You're seeing: **"Camera access denied: Could not start video source"**

## The Solution (Try in This Order)

### ✅ STEP 1: BROWSER PERMISSION (Most Common Fix)

1. Go to: **http://localhost:8000/app/attendance/**
2. Look for **camera icon 🔒** or **lock icon** in address bar
3. Click it
4. Select **"Allow"** for camera access
5. **Reload the page** (F5 or Ctrl+R)
6. Click **"Start Camera"** again

**Your browser probably just needs permission!**

---

### ✅ STEP 2: TRY DIFFERENT BROWSER

Each browser manages camera permissions separately:

- Try **Chrome** (most compatible)
- Try **Firefox**
- Try **Safari** (Mac)
- Try **Edge**

---

### ✅ STEP 3: CHECK CAMERA IN DEVICE

Is your camera actually working?

**Windows:**
- Settings → Devices → Camera
- Use "Camera" app to test

**Mac:**
- Open "Photo Booth" or "QuickTime"
- Check if camera shows video

**Linux:**
```bash
# Test camera
vlc v4l2:///dev/video0
```

---

### ✅ STEP 4: CLOSE OTHER APPS

Only one app can use camera at a time:
- Close Zoom
- Close Skype
- Close Teams
- Close OBS
- Close any other video app
- Then try again

---

### ✅ STEP 5: RESTART BROWSER

```bash
# Close browser completely
# Open it again
# Go to http://localhost:8000/app/attendance/
```

---

### ✅ STEP 6: RESTART DOCKER (If Still Not Working)

```bash
# Stop Docker
docker-compose down

# Start again
docker-compose up --build

# Wait 2-3 minutes for startup
# Try again
```

---

## Quick Checklist

```
[ ] Camera physically connected
[ ] Camera works in Photo Booth / Camera app
[ ] Other video apps closed
[ ] Browser allows camera permission
[ ] Page reloaded
[ ] Tried different browser
[ ] Docker restarted
```

---

## What NOT To Do

❌ Don't mess with `/dev/video0` permissions  
❌ Don't change Docker device mappings (not needed)  
❌ Don't run Docker with `--privileged` (not needed)  

## What TO Do

✅ Allow camera in browser (easiest)  
✅ Close other apps using camera  
✅ Reload page and try again  
✅ Use Chrome if other browsers fail  
✅ Restart Docker if needed  

---

## Expected Result

After allowing camera in browser, you should see:
1. ✅ Canvas shows live camera feed
2. ✅ "Start Camera" becomes disabled
3. ✅ "Capture Photo" becomes enabled
4. ✅ You can click "Capture Photo" to take pictures

---

## Still Having Issues?

**Check the browser console for detailed errors:**

1. Press **F12** (Developer Tools)
2. Go to **Console** tab
3. Try starting camera
4. Look for red error messages
5. Let me know what the error says

---

## For Linux Users (Advanced)

If you want Docker container to access camera directly:

In `docker-compose.yml`, uncomment:

```yaml
web:
  devices:
    - /dev/video0:/dev/video0
  privileged: true
```

Then:
```bash
docker-compose down
docker-compose up --build
```

**But honestly, just using browser permissions is simpler!**

---

## Bottom Line

**99% of the time, it's just browser permission.**

1. Click camera icon in address bar
2. Click "Allow"
3. Reload page
4. Done!

If that doesn't work, close other apps using camera and try again.
