# 🎥 Camera Access Troubleshooting Guide

## Problem: "Camera access denied: Could not start video source"

This is a common issue when running Django inside Docker. Here's how to fix it.

---

## Solution 1: Browser Permission (EASIEST - Try This First)

### Step 1: Look for Camera Icon
- Open http://localhost:8000/app/attendance/
- Look for a 🔒 or camera icon in the address bar (depends on browser)

### Step 2: Allow Camera Access
- Click the icon
- Select "Allow" for camera access
- Click "Start Camera" again

### Browser-Specific Steps

**Chrome/Chromium:**
1. Click the lock icon 🔒 next to URL
2. Click "Camera"
3. Select "Allow"
4. Reload the page

**Firefox:**
1. Click the info icon ℹ️ next to URL
2. Click "Manage Permissions"
3. Toggle Camera to "Allow"
4. Reload the page

**Safari (Mac):**
1. System Preferences → Security & Privacy → Camera
2. Allow access for Safari
3. System Preferences → Website Settings → Camera
4. Set localhost to "Allow"

**Edge:**
1. Click the lock icon 🔒 next to URL
2. Click "Manage permissions"
3. Set Camera to "Allow"
4. Reload the page

---

## Solution 2: Linux Docker Configuration

If you're on **Linux** and want Docker container camera access:

### Step 1: Update docker-compose.yml

Uncomment these lines in `docker-compose.yml`:

```yaml
web:
  devices:
    - /dev/video0:/dev/video0
  privileged: true
  network_mode: host
```

### Step 2: Check Camera Permission

```bash
# List available cameras
ls -l /dev/video*

# If permission denied, add user to video group
sudo usermod -aG video $USER

# Log out and log back in for changes to take effect
```

### Step 3: Restart Docker

```bash
docker-compose down
docker-compose up --build
```

### Step 4: Check Camera Device

```bash
# Inside container
docker-compose exec web ls -l /dev/video0

# If not found, find the correct device
docker-compose exec web ls -l /dev/
```

---

## Solution 3: Mac/Windows Docker Desktop

**Mac and Windows use Docker Desktop**, which works differently:

### Mac:
1. System Preferences → Security & Privacy → Camera
2. Grant access to Docker/browser
3. Try again

### Windows:
1. Settings → Privacy & Security → Camera
2. Enable camera access
3. Grant access to Docker/browser
4. Restart Docker Desktop
5. Try again

---

## Solution 4: Browser Issues

### Clear Browser Cache

```bash
# Chrome
Press: Ctrl+Shift+Delete (Windows) or Cmd+Shift+Delete (Mac)

# Firefox
Press: Ctrl+Shift+Delete (Windows) or Cmd+Shift+Delete (Mac)
```

Then:
1. Clear "All time"
2. Select "Cookies and other site data"
3. Select "Cached images and files"
4. Click "Clear data"
5. Reload page

### Try Different Browser

Camera permissions are browser-specific. Try:
- Chrome
- Firefox
- Safari
- Edge

---

## Solution 5: Check if Camera Works

### Test Camera in Other Apps First

**Linux:**
```bash
# Test with vlc
vlc v4l2:///dev/video0

# Or use simple test
ffplay /dev/video0
```

**Mac:**
```bash
# Use Photo Booth app to test camera
open /Applications/Photo\ Booth.app

# Or use QuickTime
open -a QuickTime\ Player
```

**Windows:**
```
Settings → Devices → Camera
Use "Camera" app to test
```

### Check if Multiple Apps Using Camera

- Close other video apps (Zoom, Skype, OBS, etc.)
- Only one app can use camera at a time
- Restart Docker after closing other apps

---

## Solution 6: Browser Console Debugging

1. Press **F12** to open Developer Tools
2. Go to **Console** tab
3. Try starting camera and watch for error messages
4. Take a screenshot of the error

**Common errors:**

| Error | Cause | Solution |
|-------|-------|----------|
| `NotAllowedError` | Permission denied | Allow in browser settings |
| `NotFoundError` | Camera not found | Check camera connection |
| `NotReadableError` | Camera in use | Close other apps |
| `SecurityError` | HTTPS required | Use localhost or HTTPS |
| `TypeError` | Browser doesn't support | Try different browser |

---

## Solution 7: Update Docker Compose

Make sure you have the latest docker-compose.yml:

```bash
cd /home/avinash/Documents/testtest/Faceify

# Backup current one
cp docker-compose.yml docker-compose.yml.backup

# Restart
docker-compose down
docker-compose up --build
```

---

## Quick Checklist

- [ ] Camera physically connected
- [ ] Camera works in other apps
- [ ] Browser has camera permission
- [ ] No other apps using camera
- [ ] Try different browser
- [ ] Restart Docker
- [ ] Clear browser cache
- [ ] Check browser console for errors

---

## Still Not Working? Try This

### Method 1: SSH into Container

```bash
docker-compose exec web bash

# Test camera in container
python3 << EOF
import cv2
cap = cv2.VideoCapture(0)
if cap.isOpened():
    print("Camera works!")
    cap.release()
else:
    print("Camera not found!")
EOF
```

### Method 2: Check Docker Logs

```bash
# View all logs
docker-compose logs web

# View last 50 lines
docker-compose logs --tail=50 web

# Follow logs in real-time
docker-compose logs -f web
```

### Method 3: Restart Everything

```bash
# Stop containers
docker-compose down

# Remove volumes (fresh start)
docker-compose down -v

# Rebuild and restart
docker-compose up --build
```

---

## Recommended Solution

**For most users (recommended):**
1. Just use **browser camera access** (Solution 1)
2. No Docker configuration needed
3. Works on Mac, Windows, and Linux
4. Simpler and more reliable

**For production on Linux:**
1. Use Docker device mapping (Solution 2)
2. More secure for server deployments
3. Better performance

---

## Testing Camera Without Django

Quick test to verify camera works:

```html
<!-- Save as test.html and open in browser -->
<!DOCTYPE html>
<html>
<head>
    <title>Camera Test</title>
</head>
<body>
    <video width="640" height="480" autoplay></video>
    <script>
        navigator.mediaDevices.getUserMedia({ video: true })
            .then(stream => {
                document.querySelector('video').srcObject = stream;
                console.log('Camera works!');
            })
            .catch(err => {
                console.error('Error:', err);
                alert('Camera access denied: ' + err.message);
            });
    </script>
</body>
</html>
```

---

## Support Contacts

If you're still having issues:

1. **Check error message in browser console** (F12 → Console tab)
2. **Check Docker logs**: `docker-compose logs web`
3. **Verify camera works** in other applications first
4. **Try different browser** (Chrome, Firefox, Safari, Edge)
5. **Restart Docker**: `docker-compose down && docker-compose up --build`

---

## Summary

**The camera feature works with the browser's built-in camera access.**

- No special Docker configuration needed for most users
- Just allow camera permission in browser
- Works on all operating systems (Mac, Windows, Linux)
- Works on all modern browsers (Chrome, Firefox, Safari, Edge)

**Try this first:**
1. Open http://localhost:8000/app/attendance/
2. Click "Start Camera"
3. Allow camera in browser popup
4. Click "Start Camera" again
5. It should work!
