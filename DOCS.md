# 📚 Documentation Guide

Tất cả tài liệu dự án REST API.

## 🚀 Bắt đầu nhanh

### **Chỉ cần một lệnh:**

```bash
bash install.sh && bash run.sh
```

👉 [QUICKSTART.md](QUICKSTART.md) - Cài đặt trong 30 giây

---

## 📖 Tài liệu chính

| File | Mục đích | Dành cho |
|------|---------|---------|
| **[README.md](README.md)** | Tài liệu chính | Mọi người |
| **[QUICKSTART.md](QUICKSTART.md)** | Cài đặt nhanh | Mới bắt đầu |
| **[INSTALLATION.md](INSTALLATION.md)** | Chi tiết cài đặt | Cần hỗ trợ |
| **[DEPLOYMENT.md](DEPLOYMENT.md)** | Triển khai VPS | DevOps/Production |
| **[AUTO_UPDATE.md](AUTO_UPDATE.md)** | Auto-update GitHub | Advanced |
| **[QUICK_AUTO_UPDATE.md](QUICK_AUTO_UPDATE.md)** | Setup webhook nhanh | Webhook setup |

---

## 🎯 Hành trình Setup

### 1️⃣ **Bước 1: Cài đặt Local**

```bash
bash install.sh
bash run.sh
```

📖 [QUICKSTART.md](QUICKSTART.md) | [INSTALLATION.md](INSTALLATION.md)

Kết quả:
- ✅ Ứng dụng chạy tại http://localhost:8000
- ✅ Database SQLite tạo tự động
- ✅ Environment configured

### 2️⃣ **Bước 2: Phát triển (Optional)**

```bash
# Sửa code
nano main.py

# Restart (auto-reload đã enabled)
bash run.sh
```

📖 [README.md](README.md) - API Endpoints

### 3️⃣ **Bước 3: Triển khai VPS (Optional)**

```bash
bash deploy.sh your-domain.com
```

📖 [DEPLOYMENT.md](DEPLOYMENT.md)

Kết quả:
- ✅ API chạy trên VPS
- ✅ HTTPS/SSL từ Let's Encrypt
- ✅ Nginx reverse proxy
- ✅ Supervisor auto-restart

### 4️⃣ **Bước 4: Auto-Update (Optional)**

```bash
bash setup-webhook.sh
```

📖 [AUTO_UPDATE.md](AUTO_UPDATE.md) | [QUICK_AUTO_UPDATE.md](QUICK_AUTO_UPDATE.md)

Kết quả:
- ✅ Push code → Auto update VPS
- ✅ GitHub webhook configured
- ✅ Zero-downtime deployment

---

## 📋 Checklist

### Cài đặt Local
- [ ] `bash install.sh`
- [ ] `bash run.sh`
- [ ] Truy cập http://localhost:8000/docs

### Triển khai VPS
- [ ] `bash deploy.sh your-domain.com`
- [ ] Kiểm tra https://your-domain.com/docs
- [ ] Setup SSL

### Auto-Update (Optional)
- [ ] `bash setup-webhook.sh`
- [ ] Tạo GitHub webhook
- [ ] Test push code

---

## 🗂️ File Structure

```
api/
├── 📁 venv/                    # Virtual environment
├── 📁 __pycache__/             # Compiled Python files
├── 📄 main.py                  # Main application
├── 📄 models.py                # Database models
├── 📄 schemas.py               # Pydantic schemas
├── 📄 database.py              # Database config
├── 📄 crud.py                  # CRUD operations
│
├── 🔧 Setup Scripts
├── 📄 install.sh               # Installation script
├── 📄 run.sh                   # Run script
├── 📄 deploy.sh                # VPS deployment
├── 📄 setup-webhook.sh         # Webhook configuration
├── 📄 update.sh                # Auto-update script
│
├── 📦 Configuration
├── 📄 requirements.txt          # Python dependencies
├── 📄 .env.example             # Environment template
├── 📄 .env                     # Environment config
├── 📄 .gitignore               # Git ignore
│
├── 🌐 Web Server
├── 📄 nginx.conf               # Nginx configuration
├── 📄 fastapi-api.service      # Systemd service
│
├── 📚 Documentation
├── 📄 README.md                # Main documentation
├── 📄 QUICKSTART.md            # Quick setup
├── 📄 INSTALLATION.md          # Detailed installation
├── 📄 DEPLOYMENT.md            # VPS deployment guide
├── 📄 AUTO_UPDATE.md           # Auto-update guide
├── 📄 QUICK_AUTO_UPDATE.md     # Quick webhook setup
├── 📄 DOCS.md                  # This file
│
└── 📦 Runtime
    ├── 📄 app.db               # SQLite database
    └── 📄 api_deploy.log       # Deploy logs
```

---

## 🚀 Scripts Available

```bash
# Installation & Running
bash install.sh              # Setup everything
bash run.sh                  # Run the app

# Deployment
bash deploy.sh DOMAIN        # Deploy to VPS
bash update.sh               # Update code from GitHub

# Configuration
bash setup-webhook.sh        # Configure GitHub webhook
bash quick-install.sh        # Quick installation
```

---

## 🔍 Key Commands

### Local Development

```bash
# Setup
bash install.sh

# Run
bash run.sh
# atau
source venv/bin/activate
uvicorn main:app --reload

# Stop (Ctrl+C in terminal)
```

### VPS Operations

```bash
# Deploy
bash deploy.sh your-domain.com

# Check status
sudo supervisorctl status fastapi-api

# View logs
sudo tail -f /var/log/api.log
sudo tail -f /var/log/api_deploy.log

# Restart
sudo supervisorctl restart fastapi-api

# Check Nginx
sudo nginx -t
sudo systemctl restart nginx
```

### GitHub Auto-Update

```bash
# Setup webhook
bash setup-webhook.sh

# Manual update
sudo supervisorctl restart fastapi-api

# View deployment logs
sudo tail -f /var/log/api_deploy.log
```

---

## 📞 Quick Support

### Installation Issues
- Xem [INSTALLATION.md](INSTALLATION.md#-troubleshooting)
- Kiểm tra: `python3 --version`, `git --version`

### Deployment Issues
- Xem [DEPLOYMENT.md](DEPLOYMENT.md#-troubleshooting)
- Kiểm tra logs: `sudo tail -f /var/log/api.log`

### Auto-Update Issues
- Xem [AUTO_UPDATE.md](AUTO_UPDATE.md#-troubleshooting)
- Kiểm tra webhook: GitHub → Repo Settings → Webhooks

---

## 🎓 Learning Path

1. **Beginner** → [QUICKSTART.md](QUICKSTART.md)
2. **Development** → [README.md](README.md)
3. **Deployment** → [DEPLOYMENT.md](DEPLOYMENT.md)
4. **Advanced** → [AUTO_UPDATE.md](AUTO_UPDATE.md)

---

## 💾 Backup Checklist

- [ ] Backup database: `cp app.db app.db.backup`
- [ ] Backup .env: `cp .env .env.backup`
- [ ] Git commit regularly

---

## 🔄 Update Flow

```
Local Development
    ↓
git push origin main
    ↓
GitHub Webhook
    ↓
VPS /webhook/github
    ↓
update.sh
    ↓
git pull + pip install + restart
    ↓
✅ New code live!
```

---

## 📊 Project Stats

- **Language**: Python 3.8+
- **Framework**: FastAPI
- **Database**: SQLite
- **Server**: Uvicorn
- **Proxy**: Nginx
- **Process Manager**: Supervisor/Systemd
- **Deployment**: Any VPS (Ubuntu/Debian/CentOS)

---

## ✨ Features

- ✅ REST API with FastAPI
- ✅ SQLite Database
- ✅ Swagger/OpenAPI Documentation
- ✅ CRUD Operations
- ✅ Nginx Reverse Proxy
- ✅ SSL/HTTPS with Let's Encrypt
- ✅ Auto-restart with Supervisor
- ✅ GitHub Webhook Integration
- ✅ Auto-update on push
- ✅ Health checks
- ✅ Logging
- ✅ Error handling

---

**Happy Coding! 🚀**

For more details, start with [QUICKSTART.md](QUICKSTART.md) or [README.md](README.md)
