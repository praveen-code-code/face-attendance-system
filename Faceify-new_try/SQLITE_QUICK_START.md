# 🚀 Quick Start Guide - SQLite Version

**Status**: ✅ Ready to Run  
**Database**: SQLite3 (File-based)  
**Docker**: Single Service

---

## ⚡ 30-Second Startup

```bash
# Navigate to project
cd /home/avinash/Documents/Faceify

# Start everything
docker-compose up --build

# Wait for completion (~2-3 minutes)
# Then open browser: http://localhost:8000
```

**That's it!** 🎉

---

## 🌐 Access URLs

| Service | URL |
|---------|-----|
| **Web App** | http://localhost:8000 |
| **Admin Panel** | http://localhost:8000/admin |
| **Attendance** | http://localhost:8000/app/attendance/ |

---

## 🔑 Default Credentials

```
Username: admin
Password: admin123
```

---

## ✅ Expected Output

You should see:
```
faceify_web_1  | Running on http://0.0.0.0:8000
```

No PostgreSQL messages. No database service startup.

---

## 🐳 Common Docker Commands

```bash
# View logs
docker-compose logs -f web

# Stop containers
docker-compose down

# Stop and remove database
docker-compose down -v

# Run Django command
docker-compose exec web python /code/fr_as/manage.py <command>

# Access shell
docker-compose exec web bash
```

---

## 🎥 Testing Face Recognition

1. Open: http://localhost:8000/app/attendance/
2. Go to Admin: http://localhost:8000/admin
3. Add students with photos
4. Allow camera permission
5. Capture and mark attendance

---

## 📊 Database Location

**Inside Container**: `/code/fr_as/db.sqlite3`  
**On Your Machine**: `/home/avinash/Documents/Faceify/fr_as/db.sqlite3`

---

## 💾 Backup Database

```bash
# Backup
cp fr_as/db.sqlite3 backup_db.sqlite3

# Restore
cp backup_db.sqlite3 fr_as/db.sqlite3
docker-compose restart web
```

---

## 🔄 Reset Database

```bash
docker-compose down -v
rm fr_as/db.sqlite3  # Optional
docker-compose up --build
```

---

## ❌ Troubleshooting

### Container won't start
```bash
docker-compose logs -f web
# Check for Python errors
```

### Port 8000 already in use
```bash
# Edit docker-compose.yml and change:
# ports:
#   - 8001:8000  (use 8001 instead)
```

### Database locked error
```bash
docker-compose down
rm fr_as/db.sqlite3
docker-compose up --build
```

---

## 📚 Full Documentation

See: `SQLITE_MIGRATION_SUMMARY.md`

---

**Ready to go!** 🎉

