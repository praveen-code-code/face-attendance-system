#!/bin/sh

echo "Making migrations for webapp app..."
python /code/fr_as/manage.py makemigrations webapp --noinput

echo "Making migrations for all apps..."
python /code/fr_as/manage.py makemigrations --noinput

echo "Running migrations..."
python /code/fr_as/manage.py migrate --noinput

echo "Creating superuser if not exists..."
python /code/fr_as/manage.py shell << END
from django.contrib.auth import get_user_model
import os

User = get_user_model()

username = os.environ.get("DJANGO_SUPERUSER_USERNAME")
email = os.environ.get("DJANGO_SUPERUSER_EMAIL")
password = os.environ.get("DJANGO_SUPERUSER_PASSWORD")

if not User.objects.filter(username=username).exists():
    User.objects.create_superuser(username, email, password)
    print("Superuser created.")
else:
    print("Superuser already exists.")
END

echo "Starting server..."
python /code/fr_as/manage.py runserver 0.0.0.0:8000