# Faceify - Quick Start Guide

## What's New (Simplified Version)

### Before ❌
- Complex streaming video feed
- Continuous face recognition processing
- High server CPU usage
- Long loading times

### After ✅
- Simple click-to-capture interface
- Single frame processing
- Low resource usage
- Instant feedback
- Clean, modern UI

---

## 🚀 Getting Started (Docker)

### 1. Prerequisites
- Docker & Docker Compose installed
- Internet connection (to download Docker images)

### 2. Start the System

```bash
cd /home/avinash/Documents/testtest/Faceify

# Start all services
docker-compose up --build

# First time only - run in another terminal:
docker-compose exec web python manage.py migrate
```

### 3. Access the Application
- **Website**: http://localhost:8000
- **Admin Panel**: http://localhost:8000/admin
- **Default Credentials**: 
  - Username: `admin`
  - Password: `admin123`

---

## 📋 Usage Steps

### Phase 1: Setup (Admin Panel)
1. Go to http://localhost:8000/admin
2. Login with `admin` / `admin123`
3. **Create Academic Year** (if needed)
4. **Create Division/Classes** (e.g., "Class A", "Class B")
5. **Add Students** with details:
   - Name
   - Email
   - Class/Grade
   - Upload 1-3 clear photos (face clearly visible)

### Phase 2: Mark Attendance
1. Click "Attendance Monitor" on home page
2. Allow camera access when browser asks
3. Click **"Start Camera"** button
4. Click **"Capture Photo"** when ready
5. System automatically:
   - Detects faces
   - Recognizes students
   - Shows results on screen
   - Marks attendance in database

### Phase 3: Review Results
- Visit admin panel → Attendance section
- See all marked attendance records
- Filter by date, student, or status

---

## 🎨 Interface Guide

### Main Page Buttons
- **Start Camera**: Initializes webcam (green button)
- **Capture Photo**: Takes snapshot (blue button)
- **Stop Camera**: Closes webcam (red button)

### Result Colors
- 🟩 **Green**: Present (marked before 7:30 AM)
- 🟧 **Orange**: Late (marked after 7:30 AM)
- 🟥 **Red**: Unknown (face not recognized)

### Status Messages
- Success (green) - Attendance marked
- Info (blue) - Processing status
- Error (red) - Problem occurred

---

## 🐳 Docker Commands

```bash
# Start containers
docker-compose up

# Start in background
docker-compose up -d

# View logs
docker-compose logs -f web

# Stop containers
docker-compose down

# Rebuild after code changes
docker-compose up --build

# Run Django management commands
docker-compose exec web python manage.py <command>

# Access container shell
docker-compose exec web bash

# Reset database
docker-compose down -v && docker-compose up --build
```

---

## 📊 Database Schema

### Students Table
- ID, Name, Email, Class/Grade
- Photo1, Photo2, Photo3 (uploaded images)
- Encoding1, Encoding2, Encoding3 (face data for recognition)

### Attendance Table
- ID, Student Name, Status (Present/Late/Absent)
- DateTime (timestamp)
- Grade (for filtering)

### Classes Table
- ID, Grade (e.g., "Class A")

---

## ⚙️ Configuration

### File Locations
- **Settings**: `fr_as/fr_as/settings.py`
- **URLs**: `fr_as/fr_as/urls.py` and `fr_as/webapp/appurls.py`
- **Templates**: `fr_as/webapp/templates/`
- **Static Files**: `fr_as/webapp/static/`
- **Database**: PostgreSQL (containerized)

### Important Settings
Edit `fr_as/fr_as/settings.py` if needed:

```python
# Attendance time threshold
LATE_TIME = datetime.time(7, 30, 0)  # Currently in TakeAttendance.py

# Face recognition threshold
FACE_MATCH_THRESHOLD = 0.5  # In SimplifiedCapture.py

# Media storage
MEDIA_ROOT = 'webapp/static/student_faces/'
```

---

## 🔧 Troubleshooting

### Docker Issues
```bash
# Rebuild and restart
docker-compose down
docker-compose up --build

# Check container health
docker-compose ps

# View detailed logs
docker-compose logs -f
```

### Camera Not Working
1. Check browser camera permissions
2. Ensure device access in docker-compose.yml:
   ```yaml
   devices:
     - /dev/video0:/dev/video0
   ```
3. Test camera: `v4l2-ctl --list-devices` (Linux)

### Face Not Recognized
1. Upload clearer, well-lit photos
2. Face should fill ~50% of image
3. Remove glasses/hats if possible
4. Ensure good lighting conditions

### Database Connection Error
```bash
# Restart database service
docker-compose restart db

# Check logs
docker-compose logs db
```

---

## 📈 Performance Tips

1. **Better Photo Quality**: Use clear, well-lit images during student setup
2. **Faster Recognition**: Use 3 different angle photos per student
3. **Reduce Lag**: Close other browser tabs
4. **Batch Processing**: Capture multiple students in one session

---

## 🔒 Security Notes

- Change default admin password after first login
- Don't share admin credentials
- Face encodings stored securely in database
- Photos stored in Docker volume (persists between restarts)

---

## 📱 Supported Browsers
- Chrome/Chromium (recommended)
- Firefox
- Safari
- Edge
- Any modern browser with camera support

---

## 🆘 Getting Help

If something goes wrong:

1. Check the validation script output
2. Review Docker logs: `docker-compose logs web`
3. Verify all files were created: `bash validate.sh`
4. Ensure Docker containers are running: `docker-compose ps`

---

## 🎓 System Flow Diagram

```
Home Page
    ↓
Click "Attendance Monitor"
    ↓
Attendance Page Loads
    ↓
Click "Start Camera" → Browser requests camera access
    ↓
Click "Capture Photo" → Photo sent to server
    ↓
Server processes:
    - Detect faces with OpenCV
    - Get face encodings
    - Compare with database
    - Mark attendance
    - Return results
    ↓
Show results on screen with status
    ↓
Repeat or Click "Stop Camera"
```

---

## 🚀 Next Steps

1. **Now**: Run `docker-compose up --build`
2. **Then**: Create student profiles in admin panel
3. **Finally**: Start taking attendance!

Enjoy your simplified Face Recognition Attendance System! 🎉
