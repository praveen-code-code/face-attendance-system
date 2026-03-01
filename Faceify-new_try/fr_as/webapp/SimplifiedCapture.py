import cv2
import face_recognition
import numpy as np
from .TakeAttendance import TakeAttendance


class SimplifiedCapture(TakeAttendance):
    """Simplified capture module for single photo attendance
    
    Architecture: Browser captures via getUserMedia → Sends to server → Server processes
    Server does NOT open camera device - only processes frames from browser
    """
    
    def __init__(self):
        super().__init__()
        self.status_key = {"L": "Late", "P": "Present", "A": "Absent"}
        self.running = False

    def start(self):
        """Initialize capture session
        
        Note: Camera access is handled by browser via getUserMedia API
        Server just prepares to receive and process frames
        """
        self.running = True

    def stop(self):
        """Stop capture session"""
        self.running = False
