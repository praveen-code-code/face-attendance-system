#!/bin/bash

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo "================================"
echo "Faceify Project Validation"
echo "================================"
echo ""

# Check required files
echo -e "${YELLOW}Checking required files...${NC}"

required_files=(
    "fr_as/manage.py"
    "fr_as/fr_as/settings.py"
    "fr_as/fr_as/urls.py"
    "fr_as/webapp/views.py"
    "fr_as/webapp/models.py"
    "fr_as/webapp/SimplifiedCapture.py"
    "fr_as/webapp/TakeAttendance.py"
    "fr_as/webapp/CreateEncods.py"
    "fr_as/webapp/appurls.py"
    "fr_as/webapp/templates/attendance.html"
    "fr_as/webapp/templates/app.html"
    "fr_as/webapp/templates/home.html"
    "docker-compose.yml"
    "Dockerfile"
    "requirements.txt"
    "entrypoint.sh"
)

missing=0
for file in "${required_files[@]}"; do
    if [ -f "$file" ]; then
        echo -e "${GREEN}✓${NC} $file"
    else
        echo -e "${RED}✗${NC} $file (MISSING)"
        missing=$((missing + 1))
    fi
done

echo ""
if [ $missing -eq 0 ]; then
    echo -e "${GREEN}All required files present!${NC}"
else
    echo -e "${RED}Missing $missing files!${NC}"
    exit 1
fi

echo ""
echo -e "${YELLOW}Checking file structure...${NC}"

# Check for critical imports in views.py
if grep -q "SimplifiedCapture" fr_as/webapp/views.py; then
    echo -e "${GREEN}✓${NC} SimplifiedCapture imported in views.py"
else
    echo -e "${RED}✗${NC} SimplifiedCapture not imported in views.py"
fi

if grep -q "def attendance" fr_as/webapp/views.py; then
    echo -e "${GREEN}✓${NC} attendance view exists"
else
    echo -e "${RED}✗${NC} attendance view missing"
fi

if grep -q "def capture_photo" fr_as/webapp/views.py; then
    echo -e "${GREEN}✓${NC} capture_photo view exists"
else
    echo -e "${RED}✗${NC} capture_photo view missing"
fi

# Check SimplifiedCapture class
if grep -q "class SimplifiedCapture" fr_as/webapp/SimplifiedCapture.py; then
    echo -e "${GREEN}✓${NC} SimplifiedCapture class defined"
else
    echo -e "${RED}✗${NC} SimplifiedCapture class not found"
fi

if grep -q "def process_frame" fr_as/webapp/SimplifiedCapture.py; then
    echo -e "${GREEN}✓${NC} process_frame method exists"
else
    echo -e "${RED}✗${NC} process_frame method missing"
fi

# Check URL routes
if grep -q "path('attendance/'" fr_as/webapp/appurls.py; then
    echo -e "${GREEN}✓${NC} attendance URL route configured"
else
    echo -e "${RED}✗${NC} attendance URL route missing"
fi

if grep -q "path('capture_photo/'" fr_as/webapp/appurls.py; then
    echo -e "${GREEN}✓${NC} capture_photo URL route configured"
else
    echo -e "${RED}✗${NC} capture_photo URL route missing"
fi

# Check attendance.html
if grep -q "startCamera" fr_as/webapp/templates/attendance.html; then
    echo -e "${GREEN}✓${NC} startCamera function in attendance.html"
else
    echo -e "${RED}✗${NC} startCamera function missing"
fi

if grep -q "capturePhoto" fr_as/webapp/templates/attendance.html; then
    echo -e "${GREEN}✓${NC} capturePhoto function in attendance.html"
else
    echo -e "${RED}✗${NC} capturePhoto function missing"
fi

echo ""
echo -e "${YELLOW}Checking Docker configuration...${NC}"

if grep -q "services:" docker-compose.yml; then
    echo -e "${GREEN}✓${NC} docker-compose.yml valid"
else
    echo -e "${RED}✗${NC} docker-compose.yml invalid"
fi

if grep -q "python:3.10" Dockerfile; then
    echo -e "${GREEN}✓${NC} Dockerfile uses Python 3.10"
else
    echo -e "${RED}✗${NC} Dockerfile Python version mismatch"
fi

echo ""
echo -e "${YELLOW}Checking dependencies...${NC}"

if grep -q "Django" requirements.txt; then
    echo -e "${GREEN}✓${NC} Django in requirements"
else
    echo -e "${RED}✗${NC} Django missing from requirements"
fi

if grep -q "face-recognition" requirements.txt; then
    echo -e "${GREEN}✓${NC} face-recognition in requirements"
else
    echo -e "${RED}✗${NC} face-recognition missing from requirements"
fi

if grep -q "opencv-python-headless" requirements.txt; then
    echo -e "${GREEN}✓${NC} opencv-python-headless in requirements"
else
    echo -e "${RED}✗${NC} opencv-python-headless missing from requirements"
fi

echo ""
echo "================================"
echo -e "${GREEN}Validation Complete!${NC}"
echo "================================"
echo ""
echo "Next steps:"
echo "1. cd /home/avinash/Documents/testtest/Faceify"
echo "2. docker-compose up --build"
echo "3. Open http://localhost:8000"
echo ""
