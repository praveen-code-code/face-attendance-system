# 🚀 Gmail Password Setup - Super Easy

## Option 1: Automatic Setup (Easiest - Recommended)

```bash
cd /home/avinash/Documents/testtest/Faceify
bash setup-gmail.sh
```

This script will:
1. ✅ Ask for your Gmail app password
2. ✅ Save it to `.env` file
3. ✅ Restart Docker automatically

---

## Option 2: Manual Setup (5 seconds)

### Step 1: Edit `.env` file
```bash
nano .env
```

Change:
```
GMAIL_PASSWORD=your_gmail_app_password_here
```

To:
```
GMAIL_PASSWORD=abcd1234efgh5678
```

(Use your actual 16-character Gmail app password)

### Step 2: Restart Docker
```bash
docker-compose down
docker-compose up --build
```

---

## Option 3: Hardcode in Code (Simplest but Less Secure)

Edit [webapp/admin.py](webapp/admin.py#L54):

Change:
```python
email_sender = 'louis.zhang@student.merlionis.sch.id'
email_password = os.environ.get('GMAIL_PASSWORD') or os.environ.get('Python Gmail Password')
```

To:
```python
email_sender = 'louis.zhang@student.merlionis.sch.id'
email_password = 'your_16_character_app_password'  # Replace with actual password
```

⚠️ **Note**: This is NOT recommended for production as password will be in code.

---

## 📧 How to Get Gmail App Password

1. Go to: https://myaccount.google.com/
2. Click: **Security** (left sidebar)
3. Scroll to: **App passwords**
4. Select: **Mail** & **Windows Computer**
5. Google will show you a 16-character password
6. Copy and use it

---

## ✅ Test It Works

After setup:

1. Open: http://localhost:8000/admin/
2. Go to: **Attendance**
3. Click: **Send** button
4. Should see: ✅ "Attendance emails sent successfully!"

---

## Files Created/Modified

| File | Status |
|------|--------|
| `.env` | ✅ Created (for your password) |
| `.env.example` | ✅ Created (template) |
| `docker-compose.yml` | ✅ Updated (to read from .env) |
| `setup-gmail.sh` | ✅ Created (automatic setup) |
| `webapp/admin.py` | ✅ Already has error handling |

---

## 🎯 Recommended: Use Option 1

```bash
bash setup-gmail.sh
```

It's the easiest and safest!

---

**Status**: ✅ Ready to use  
**Time**: 2 minutes  
**Difficulty**: Very Easy
