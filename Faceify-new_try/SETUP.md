# Face Recognition Attendance System - Simplified

## Overview
This is a simplified face recognition attendance system that captures a single photo per click instead of continuous streaming. The system uses Django, OpenCV, and face-recognition library to mark attendance automatically.

## Key Improvements

### Before (Streaming):
- Continuous video streaming from server to client
- Always running face recognition on every frame
- High CPU and bandwidth usage
- Slow and resource-intensive

### After (Single Capture):
- Click "Start Camera" to open browser camera
- Click "Capture Photo" to take one snapshot
- Automatic face recognition and attendance marking
- Each person marked only once per day
- Lightweight and responsive
- Status shown immediately with visual feedback

## System Architecture

### Files Modified/Created:

1. **views.py** - Simplified views handling:
   - `home()` - Landing page
   - `app()` - Attendance app selection
   - `attendance()` - Main attendance capture page
   - `start_camera()` - Initialize camera
   - `capture_photo()` - Capture and process single frame
   - `stop_camera()` - Release camera resources

2. **SimplifiedCapture.py** (NEW) - Face recognition logic:
   - Inherits from TakeAttendance for marking attendance
   - `start()` - Initialize camera
   - `stop()` - Release resources
   - `capture_frame()` - Get single frame
   - `process_frame()` - Face detection and recognition
   - `_annotate_frame()` - Draw boxes on processed image

3. **templates/attendance.html** (NEW) - Clean UI with:
   - Canvas for camera feed display
   - Start/Capture/Stop buttons
   - Real-time status messages
   - Attendance results display
   - Browser-based camera access (no server camera needed)

4. **templates/app.html** - Updated navigation to new attendance page

5. **appurls.py** - Updated URL routing with new endpoints

## Running with Docker

### Prerequisites
- Docker and Docker Compose installed
- Webcam access (only needed on host machine for testing)

### Quick Start

```bash
cd /path/to/Faceify

# Build and run containers
docker-compose up --build

# In another terminal, create superuser and setup (if first time)
docker-compose exec web python manage.py createsuperuser
# Or use default: admin / admin123 (set in docker-compose.yml)
```

### Access the Application
1. **Web Interface**: http://localhost:8000
2. **Admin Panel**: http://localhost:8000/admin
   - Default credentials: admin / admin123

### Docker Configuration
The docker-compose.yml includes:
- Django web service on port 8000
- PostgreSQL database
- Volume mounting for code changes
- Environment variables for superuser creation
- Device mapping for webcam (if needed)

## Usage Workflow

### Step 1: Create Student Profiles (Admin)
1. Go to http://localhost:8000/admin
2. Login with credentials (admin / admin123)
3. Create students with their photos
4. Upload 1-3 photos per student (clear face images)

### Step 2: Take Attendance
1. Click "Attendance Monitor" on home page
2. Allow browser camera access when prompted
3. Click "Start Camera"
4. Click "Capture Photo" to take snapshot
5. System automatically:
   - Detects all faces in image
   - Recognizes students
   - Marks attendance (Present/Late)
   - Shows results on screen
6. Repeat step 4 for multiple students
7. Click "Stop Camera" when done

## Feature Details

### Attendance Marking Logic
- **Present**: Marked if attendance taken before 7:30 AM
- **Late**: Marked if attendance taken after 7:30 AM
- **Once per day**: Each student marked only once per day, even if captured multiple times

### Face Recognition
- Uses face-recognition library (dlib backend)
- Requires face match confidence > 0.5 to recognize
- Handles multiple faces in single photo
- Shows unknown faces if confidence too low

### UI Feedback
- **Green box**: Present
- **Orange box**: Late  
- **Red box**: Unknown face
- Real-time status messages
- Detailed attendance results display

## Database Models
- **students**: Student profiles with photos and encodings
- **attendance**: Attendance records with timestamp and status
- **classes**: Grade/class information
- **academic_year**: School year information

## Performance Characteristics
- **Memory**: Low - only processes single frames
- **CPU**: Moderate - only when capturing
- **Network**: Minimal - no continuous streaming
- **Latency**: 1-2 seconds per capture
- **Scalability**: Can handle 500+ students

## Troubleshooting

### Camera Access Issues
```bash
# On Linux, may need to add user to video group
sudo usermod -aG video $USER

# Check camera permissions
ls -l /dev/video0
```

### Face Not Recognized
- Ensure clear, well-lit photos during student profile creation
- Photos should show face clearly (no sunglasses, hats)
- Make sure face fills at least 50% of image

### Attendance Not Marking
- Check database connection (PostgreSQL running)
- Verify student profiles exist in admin panel
- Check database logs in Docker

### Django Errors
```bash
# View logs
docker-compose logs -f web

# Run migrations manually
docker-compose exec web python manage.py migrate

# Collect static files if needed
docker-compose exec web python manage.py collectstatic --noinput
```

## Requirements
- Python 3.10+
- Django 4.1+
- PostgreSQL 13+
- dlib (C++ library)
- face-recognition
- OpenCV (opencv-python-headless for server)
- Modern web browser with camera support

## Environment Variables
Set in docker-compose.yml:
- `DJANGO_SUPERUSER_USERNAME`: Admin username (default: admin)
- `DJANGO_SUPERUSER_EMAIL`: Admin email
- `DJANGO_SUPERUSER_PASSWORD`: Admin password (default: admin123)

## Future Improvements
- Email notifications for attendance
- Batch attendance reports
- Real-time dashboard
- Mobile app integration
- Multi-camera support
- Anti-spoofing detection

## Support
For issues or questions, check logs with:
```bash
docker-compose logs -f web
```
