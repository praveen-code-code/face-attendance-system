from django.urls import path
from webapp import views

urlpatterns = [
    path('', views.app, name='app'),
    path('attendance/', views.attendance, name='attendance'),
    path('start_camera/', views.start_camera, name='start_camera'),
    path('capture_photo/', views.capture_photo, name='capture_photo'),
    path('stop_camera/', views.stop_camera, name='stop_camera'),
]
