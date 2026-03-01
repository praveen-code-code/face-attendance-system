# 🔧 SQLite Database Commands - Reference Guide

**For Faceify Face Recognition Attendance System**

---

## 🚀 Quick Start

```bash
# Navigate to project
cd /home/avinash/Documents/Faceify

# Build and run (first time)
docker-compose up --build

# Or just run (after build)
docker-compose up

# Access application
# Web: http://localhost:8000
# Admin: http://localhost:8000/admin
```

---

## 🐳 Docker Commands

### Start & Stop
```bash
# Start in foreground (see logs)
docker-compose up

# Start in background
docker-compose up -d

# Stop containers
docker-compose down

# Stop and remove everything (including database!)
docker-compose down -v
```

### View Logs
```bash
# All services
docker-compose logs

# Tail web service (follow)
docker-compose logs -f web

# Last 50 lines
docker-compose logs -f --tail=50 web

# Specific timestamp
docker-compose logs --since 10m
```

### Access Container
```bash
# Get shell access
docker-compose exec web bash

# Run Python shell
docker-compose exec web python /code/fr_as/manage.py shell

# Run management command
docker-compose exec web python /code/fr_as/manage.py <command>
```

---

## 🗄️ Database Management

### Initialize Database
```bash
# Automatic (runs on startup via entrypoint.sh)
# Manually if needed:
docker-compose exec web python /code/fr_as/manage.py migrate
```

### Create Migrations
```bash
# After model changes
docker-compose exec web python /code/fr_as/manage.py makemigrations

# Show migrations status
docker-compose exec web python /code/fr_as/manage.py showmigrations

# Revert migrations
docker-compose exec web python /code/fr_as/manage.py migrate webapp <migration_name>
```

### Database Shell
```bash
# Open SQLite interactive shell
docker-compose exec web sqlite3 /code/fr_as/db.sqlite3

# Or from outside container
sqlite3 fr_as/db.sqlite3

# Example SQLite commands:
# .tables                    - List all tables
# SELECT * FROM auth_user;   - Query users
# .exit                      - Exit
```

### Query Database
```bash
# Count students
sqlite3 fr_as/db.sqlite3 "SELECT COUNT(*) FROM webapp_student;"

# List all attendance records
sqlite3 fr_as/db.sqlite3 "SELECT * FROM webapp_attendance LIMIT 10;"

# Export to CSV
sqlite3 fr_as/db.sqlite3 ".mode csv" "SELECT * FROM webapp_attendance;" > attendance.csv
```

---

## 📊 User & Superuser Management

### Create Superuser
```bash
# Interactive
docker-compose exec web python /code/fr_as/manage.py createsuperuser

# Non-interactive
docker-compose exec web python /code/fr_as/manage.py createsuperuser \
  --noinput \
  --username admin \
  --email admin@example.com

# Auto-created from environment variables (default)
# Username: admin
# Password: admin123
```

### Change Password
```bash
# Django shell
docker-compose exec web python /code/fr_as/manage.py shell

# Then in Python shell:
from django.contrib.auth.models import User
user = User.objects.get(username='admin')
user.set_password('newpassword')
user.save()
```

### Delete User
```bash
# Django shell
docker-compose exec web python /code/fr_as/manage.py shell

# Then in Python shell:
from django.contrib.auth.models import User
User.objects.filter(username='admin').delete()
```

---

## 💾 Backup & Restore

### Backup Database
```bash
# Simple file copy
cp fr_as/db.sqlite3 backup_db.sqlite3

# Timestamped backup
cp fr_as/db.sqlite3 backup_$(date +%Y%m%d_%H%M%S).sqlite3

# While container running
docker-compose exec web cp /code/fr_as/db.sqlite3 /code/db_backup.sqlite3
```

### Export to JSON (Django)
```bash
# Export all data
docker-compose exec web python /code/fr_as/manage.py dumpdata > backup.json

# Export specific app
docker-compose exec web python /code/fr_as/manage.py dumpdata webapp > webapp_backup.json

# Export specific model
docker-compose exec web python /code/fr_as/manage.py dumpdata webapp.student > students_backup.json
```

### Restore from JSON
```bash
# Restore all data
docker-compose exec web python /code/fr_as/manage.py loaddata backup.json

# Restore specific model
docker-compose exec web python /code/fr_as/manage.py loaddata students_backup.json
```

### Restore Database File
```bash
# Stop container
docker-compose down

# Restore backup
cp backup_db.sqlite3 fr_as/db.sqlite3

# Start container
docker-compose up
```

---

## 🔄 Reset & Clean Database

### Delete Database File
```bash
# Stop container
docker-compose down

# Remove database
rm fr_as/db.sqlite3

# Start fresh
docker-compose up --build
```

### Clear All Data
```bash
# Using Django
docker-compose exec web python /code/fr_as/manage.py flush --no-input

# Database will be cleared but schema remains
# Auto-creates superuser after flush
```

### Reset Specific App
```bash
# Remove all objects from webapp
docker-compose exec web python /code/fr_as/manage.py shell

# In Python shell:
from django.apps import apps
app = apps.get_app_config('webapp')
for model in app.get_models():
    model.objects.all().delete()
```

---

## 📁 Database File Location

### Inside Container
```
/code/fr_as/db.sqlite3
```

### On Your Machine
```
/home/avinash/Documents/Faceify/fr_as/db.sqlite3
```

### Docker Volume
```bash
# List volumes
docker volume ls

# Inspect volume
docker volume inspect faceify_default

# Database is stored in container's /code directory
# which is mounted from your host machine
```

---

## 🔍 Database Inspection

### List Tables
```bash
sqlite3 fr_as/db.sqlite3 ".tables"

# Output:
# auth_group                  django_session
# auth_group_permissions      webapp_attendance
# auth_permission             webapp_classes
# auth_user                   webapp_division
# auth_user_groups            webapp_student
# auth_user_user_permissions  webapp_academic_year
# django_admin_log
# django_content_type
# django_migrations
```

### Check Schema
```bash
# View table structure
sqlite3 fr_as/db.sqlite3 ".schema webapp_student"

# View indexes
sqlite3 fr_as/db.sqlite3 "SELECT * FROM sqlite_master WHERE type='index';"

# View table size
sqlite3 fr_as/db.sqlite3 "SELECT page_count * page_size as size FROM pragma_page_count(), pragma_page_size();"
```

### Count Records
```bash
# Count all records
sqlite3 fr_as/db.sqlite3 "SELECT 'Students: ' || COUNT(*) FROM webapp_student UNION SELECT 'Attendance: ' || COUNT(*) FROM webapp_attendance;"

# Count by class
sqlite3 fr_as/db.sqlite3 "SELECT grade, COUNT(*) FROM webapp_student GROUP BY grade;"
```

---

## 🚨 Troubleshooting

### "database is locked" Error
```bash
# Solution: Restart container
docker-compose restart web

# Or restart everything
docker-compose down
docker-compose up
```

### Database File Permissions
```bash
# Check permissions
ls -lh fr_as/db.sqlite3

# Fix if needed
chmod 666 fr_as/db.sqlite3

# Or inside container
docker-compose exec web chmod 666 /code/fr_as/db.sqlite3
```

### Check Database Integrity
```bash
# Run SQLite integrity check
sqlite3 fr_as/db.sqlite3 "PRAGMA integrity_check;"

# Should output: ok
```

### Vacuum Database (Cleanup)
```bash
# Optimize database size
sqlite3 fr_as/db.sqlite3 "VACUUM;"

# Analyze for better performance
sqlite3 fr_as/db.sqlite3 "ANALYZE;"
```

---

## 📊 Performance Tips

### Create Indexes
```bash
# Django automatically creates indexes for ForeignKeys
# But you can add custom ones:

sqlite3 fr_as/db.sqlite3 "CREATE INDEX idx_student_name ON webapp_student(name);"
sqlite3 fr_as/db.sqlite3 "CREATE INDEX idx_attendance_date ON webapp_attendance(datetime);"
```

### Monitor Database Size
```bash
# Check current size
ls -lh fr_as/db.sqlite3

# Monitor growth
watch -n 5 'ls -lh fr_as/db.sqlite3'
```

### Enable WAL Mode (Better Concurrency)
```bash
sqlite3 fr_as/db.sqlite3 "PRAGMA journal_mode=WAL;"

# Check current mode
sqlite3 fr_as/db.sqlite3 "PRAGMA journal_mode;"
```

---

## 🔗 Related Files

- **Settings**: `fr_as/fr_as/settings.py` (DATABASES config)
- **Models**: `fr_as/webapp/models.py` (Database schema)
- **Migrations**: `fr_as/webapp/migrations/` (Schema history)
- **Django Shell**: `docker-compose exec web python /code/fr_as/manage.py shell`
- **Admin Panel**: http://localhost:8000/admin

---

## 📚 Django Management Commands

```bash
# Full list of commands
docker-compose exec web python /code/fr_as/manage.py help

# Check system
docker-compose exec web python /code/fr_as/manage.py check

# Show migrations
docker-compose exec web python /code/fr_as/manage.py showmigrations

# Collect static files
docker-compose exec web python /code/fr_as/manage.py collectstatic --noinput

# Clear cache
docker-compose exec web python /code/fr_as/manage.py clear_cache
```

---

## ✅ Quick Reference

| Task | Command |
|------|---------|
| Start App | `docker-compose up --build` |
| Stop App | `docker-compose down` |
| Reset DB | `docker-compose down -v && rm fr_as/db.sqlite3 && docker-compose up --build` |
| Backup DB | `cp fr_as/db.sqlite3 backup.sqlite3` |
| View Logs | `docker-compose logs -f web` |
| Django Shell | `docker-compose exec web python /code/fr_as/manage.py shell` |
| DB Shell | `sqlite3 fr_as/db.sqlite3` |
| Admin Panel | http://localhost:8000/admin |

---

**Last Updated**: March 1, 2026  
**Status**: ✅ SQLite Migration Complete

