#!/bin/bash

# System Readiness Check
echo "======================================"
echo "Face Recognition Attendance System"
echo "System Readiness Check"
echo "======================================"
echo ""

# Check Docker
echo "[1] Docker Status..."
if docker ps > /dev/null 2>&1; then
    RUNNING=$(docker ps --format "{{.Names}}" | grep -E "faceify" | wc -l)
    if [ $RUNNING -eq 2 ]; then
        echo "✅ Docker containers running (2/2)"
        docker ps --filter "name=faceify" --format "table {{.Names}}\t{{.Status}}"
    else
        echo "⚠️  Only $RUNNING/2 containers running"
        echo "    Run: docker-compose up --build"
    fi
else
    echo "❌ Docker not running"
    exit 1
fi

echo ""
echo "[2] Network Connectivity..."
if curl -s http://localhost:8000 > /dev/null 2>&1; then
    HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8000)
    if [ "$HTTP_CODE" == "302" ] || [ "$HTTP_CODE" == "200" ]; then
        echo "✅ Django server responding (HTTP $HTTP_CODE)"
    else
        echo "⚠️  Django server returned HTTP $HTTP_CODE"
    fi
else
    echo "❌ Cannot connect to localhost:8000"
    echo "    Wait a few seconds and try again"
fi

echo ""
echo "[3] Database Status..."
if docker exec faceify_db_1 pg_isready -U user -d attendance_system > /dev/null 2>&1; then
    echo "✅ PostgreSQL database ready"
else
    echo "⚠️  Database initializing (wait a moment)"
fi

echo ""
echo "[4] File Structure..."
if [ -f /home/avinash/Documents/testtest/Faceify/fr_as/webapp/SimplifiedCapture.py ]; then
    echo "✅ SimplifiedCapture.py present"
else
    echo "❌ SimplifiedCapture.py missing"
fi

if [ -f /home/avinash/Documents/testtest/Faceify/fr_as/webapp/views.py ]; then
    echo "✅ views.py present"
else
    echo "❌ views.py missing"
fi

if [ -f /home/avinash/Documents/testtest/Faceify/fr_as/webapp/templates/attendance.html ]; then
    echo "✅ attendance.html present"
else
    echo "❌ attendance.html missing"
fi

echo ""
echo "[5] API Endpoints..."
echo "   GET  http://localhost:8000               → Home page"
echo "   GET  http://localhost:8000/app/          → App dashboard"
echo "   GET  http://localhost:8000/app/attendance/ → Attendance interface"
echo "   POST http://localhost:8000/app/start_camera/ → Initialize session"
echo "   POST http://localhost:8000/app/capture_photo/ → Process frame"
echo "   POST http://localhost:8000/app/stop_camera/ → End session"

echo ""
echo "======================================"
echo "Ready to Test!"
echo "======================================"
echo ""
echo "Next steps:"
echo "1. Open browser: http://localhost:8000"
echo "2. Navigate to 'Attendance' page"
echo "3. Click 'Start Camera' button"
echo "4. Allow camera permission when prompted"
echo "5. Click 'Capture Photo' to take attendance"
echo ""
