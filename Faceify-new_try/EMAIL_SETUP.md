# 📧 Email Configuration Guide

## Problem Fixed

The error `'NoneType' object has no attribute 'encode'` was happening because the email password environment variable was not set.

## Solution Implemented

Your `admin.py` has been updated with:
- ✅ Proper error handling for missing credentials
- ✅ Validation before attempting SMTP login
- ✅ User-friendly error messages in Django admin
- ✅ Proper connection cleanup

## How to Configure Email

### Step 1: Get Gmail App Password

1. Go to: https://myaccount.google.com/
2. Select "Security" in left sidebar
3. Scroll down to "App passwords"
4. Select App: Mail
5. Select Device: Windows Computer (or your device)
6. Get the 16-character password

### Step 2: Set Environment Variable in Docker

**Option A: Update docker-compose.yml**
```yaml
environment:
  - GMAIL_PASSWORD=your_16_character_app_password_here
```

**Option B: Set in entrypoint.sh**
```bash
export GMAIL_PASSWORD="your_16_character_app_password_here"
```

### Step 3: Update Email Address (if needed)

Edit [webapp/admin.py](webapp/admin.py#L54) and change:
```python
email_sender = 'louis.zhang@student.merlionis.sch.id'
```

To your actual Gmail address.

### Step 4: Rebuild and Restart Docker

```bash
docker-compose down
docker-compose up --build
```

## How It Works

When you click "Send" in admin:

1. ✅ Validates `GMAIL_PASSWORD` environment variable is set
2. ✅ Connects to Gmail SMTP server
3. ✅ Authenticates with email and password
4. ✅ Sends attendance emails to form teachers
5. ✅ Closes connection cleanly
6. ✅ Shows success/error message in admin

## Error Handling

If anything goes wrong:

| Error | Solution |
|-------|----------|
| "Email credentials not configured" | Set GMAIL_PASSWORD environment variable |
| "Gmail authentication failed" | Check email and password are correct |
| "Error sending emails" | Check form_teacher emails are valid |

## Testing

After configuration:

1. Go to Django Admin: http://localhost:8000/admin/
2. Go to Attendance list
3. Click "Send" action button
4. Should see success message
5. Emails sent to all form teachers

## Troubleshooting

**Problem**: Still getting AttributeError?
- Solution: Make sure Docker has been rebuilt after setting environment variable
  ```bash
  docker-compose up --build
  ```

**Problem**: "Gmail authentication failed"?
- Solution: 
  - Use App Password, not your regular Gmail password
  - Enable "Less secure app access" if not using App Password
  - Check email address is correct

**Problem**: No emails received?
- Solution:
  - Check form_teacher email addresses are valid
  - Check spam folder
  - Verify students have attendance records for today

## Important Notes

⚠️ **Never commit passwords to Git**
- Environment variables are only in Docker
- Local development should use .env file
- Production should use secret management system

✅ **Gmail Security**
- Always use App Passwords, not regular passwords
- Don't share your password
- Revoke App Passwords when no longer needed

## Files Modified

- ✅ [webapp/admin.py](webapp/admin.py) - Added error handling and validation

---

**Status**: Ready for email configuration  
**Next Step**: Set GMAIL_PASSWORD environment variable and restart Docker
