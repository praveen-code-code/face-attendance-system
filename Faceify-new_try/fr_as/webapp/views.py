from django.shortcuts import render, redirect
from django.http import JsonResponse
from django.views.decorators.http import require_http_methods
from django.views.decorators.csrf import csrf_exempt
from .models import students
from .CreateEncods import CreateEncods
from .SimplifiedCapture import SimplifiedCapture
from .TakeAttendance import TakeAttendance
from django.contrib import messages
import base64
import cv2
import numpy as np
import face_recognition

# Lazy initialization - capture instance is created on first use
_capture_instance = None

def get_capture():
    """Lazy initialization of SimplifiedCapture to avoid database access during startup"""
    global _capture_instance
    if _capture_instance is None:
        _capture_instance = SimplifiedCapture()
    return _capture_instance

def home(request):
    if request.user_agent.is_pc:
        return render(request, 'home.html')
    else:
        return redirect('admin:index')

def app(request):
    if request.user_agent.is_pc:
        return render(request, 'app.html')
    else:
        return redirect('admin:index')

def attendance(request):
    """Main attendance page with start/capture buttons"""
    if request.user_agent.is_pc:
        profiles = students.objects.all()
        if len(profiles) > 0:
            # Create encodings if they don't exist
            encodings = CreateEncods()
            encodings.create_encodings(request)
            return render(request, 'attendance.html')
        else:
            messages.warning(request, 'Please create at least one student profile before continuing!')
            return redirect('app')
    else:
        return redirect('admin:index')

@require_http_methods(["POST"])
@csrf_exempt
def start_camera(request):
    """Initialize camera session
    
    Note: Actual camera access is handled by browser's getUserMedia
    This just initializes the server-side capture module
    """
    try:
        get_capture().start()
        return JsonResponse({
            'status': 'success', 
            'message': 'Camera session started. Allow browser camera access when prompted.'
        })
    except Exception as e:
        return JsonResponse({'status': 'error', 'message': str(e)}, status=400)

@require_http_methods(["POST"])
@csrf_exempt
def capture_photo(request):
    """Process uploaded photo frame and mark attendance
    
    Receives JPEG frame from browser, processes for face recognition
    """
    try:
        # Get uploaded file
        if 'photo' not in request.FILES:
            return JsonResponse({'status': 'error', 'message': 'No photo provided'}, status=400)
        
        photo_file = request.FILES['photo']
        
        # Read image from uploaded file
        img_data = photo_file.read()
        nparr = np.frombuffer(img_data, np.uint8)
        frame = cv2.imdecode(nparr, cv2.IMREAD_COLOR)
        
        if frame is None:
            return JsonResponse({'status': 'error', 'message': 'Failed to decode image'}, status=400)
        
        # Process frame for face recognition and mark attendance
        result = process_attendance_frame(frame, get_capture())
        
        # Encode frame to base64 for frontend display
        ret, buffer = cv2.imencode('.jpg', result['frame'])
        frame_base64 = base64.b64encode(buffer).decode('utf-8')
        
        response = {
            'status': 'success',
            'frame': f'data:image/jpeg;base64,{frame_base64}',
            'attendance_results': result['attendance_results'],
            'message': result['message']
        }
        
        return JsonResponse(response)
    except Exception as e:
        print(f"Error in capture_photo: {str(e)}")
        import traceback
        traceback.print_exc()
        return JsonResponse({'status': 'error', 'message': f'Processing error: {str(e)}'}, status=400)

@require_http_methods(["POST"])
@csrf_exempt
def stop_camera(request):
    """Stop camera session"""
    try:
        get_capture().stop()
        return JsonResponse({'status': 'success', 'message': 'Camera session stopped'})
    except Exception as e:
        return JsonResponse({'status': 'error', 'message': str(e)}, status=400)


def process_attendance_frame(frame, capture_module):
    """
    Process a frame for face recognition and mark attendance
    
    Args:
        frame: numpy array (cv2 image)
        capture_module: SimplifiedCapture instance with TakeAttendance methods
        
    Returns:
        dict: Contains attendance_results, message, and annotated frame
    """
    attendance_results = []
    
    # Resize and convert for face recognition
    imgS = cv2.resize(frame, (0, 0), None, 0.25, 0.25)
    imgS = cv2.cvtColor(imgS, cv2.COLOR_BGR2RGB)

    # Detect faces
    try:
        facesCurFrame = face_recognition.face_locations(imgS)
        encodesCurFrame = face_recognition.face_encodings(imgS, facesCurFrame)
    except Exception as e:
        print(f"Face detection error: {str(e)}")
        return {
            'attendance_results': [],
            'message': f'Face detection error: {str(e)}',
            'frame': frame
        }

    if len(facesCurFrame) == 0:
        return {
            'attendance_results': [],
            'message': 'No faces detected in the image',
            'frame': frame
        }

    # Process each detected face
    for encodeFace, faceLoc in zip(encodesCurFrame, facesCurFrame):
        try:
            faceDis = face_recognition.face_distance(capture_module.encodeListKnown, encodeFace)
            matchIndex = np.argmin(faceDis)

            person_info = {
                'name': 'Unknown',
                'status': 'Unknown',
                'message': 'Face not recognized'
            }

            # Check if face matches any known student
            if faceDis[matchIndex] < 0.5:
                name_class = capture_module.classNames[matchIndex]
                name, grade = name_class.split('(')[0].strip(), name_class.split('(')[1][:-1]
                
                # Mark attendance
                result = capture_module.markAttendance(name)
                status = capture_module.status_key[result[0]]
                time = result[1].strftime("%H:%M:%S")
                
                person_info = {
                    'name': name,
                    'grade': grade,
                    'status': status,
                    'time': time,
                    'message': f'{name} marked as {status} at {time}'
                }
            
            attendance_results.append(person_info)
        except Exception as e:
            print(f"Face processing error: {str(e)}")
            attendance_results.append({
                'name': 'Error',
                'status': 'Error',
                'message': f'Processing error: {str(e)}'
            })

    # Draw boxes on frame
    annotated_frame = annotate_frame(frame, facesCurFrame, attendance_results, capture_module)
    
    message = f'Processed {len(attendance_results)} face(s)'
    
    return {
        'attendance_results': attendance_results,
        'message': message,
        'frame': annotated_frame
    }


def annotate_frame(frame, faces_cur_frame, attendance_results, capture_module):
    """Draw face boxes and labels on frame"""
    annotated_frame = frame.copy()
    
    for i, (faceLoc, person_info) in enumerate(zip(faces_cur_frame, attendance_results)):
        y1, x2, y2, x1 = faceLoc
        y1, x2, y2, x1 = y1*4, x2*4, y2*4, x1*4
        
        # Determine color based on status
        if person_info.get('status') == 'Present':
            color = (0, 255, 0)  # Green
        elif person_info.get('status') == 'Late':
            color = (0, 165, 255)  # Orange
        else:
            color = (0, 0, 255)  # Red
        
        # Draw rectangle
        cv2.rectangle(annotated_frame, (x1, y1), (x2, y2), color, 2)
        cv2.rectangle(annotated_frame, (x1, y2-35), (x2, y2), color, cv2.FILLED)
        
        # Draw label
        label = person_info.get('name', 'Unknown')
        if person_info.get('grade'):
            label += f" ({person_info['grade']})"
        
        cv2.putText(annotated_frame, label, (x1+6, y2-6), 
                   cv2.FONT_HERSHEY_COMPLEX, 1, (255, 255, 255), 2)
    
    return annotated_frame
