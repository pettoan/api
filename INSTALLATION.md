# 🚀 Installation Guide

Cài đặt REST API chỉ bằng **một lệnh duy nhất**!

## ⚡ Cách nhanh nhất

### Option 1: Script Installation (Khuyến nghị)

```bash
bash install.sh
```

Xong! Script sẽ tự động:
- ✅ Kiểm tra Python & Git
- ✅ Tạo virtual environment
- ✅ Cài dependencies
- ✅ Tạo database
- ✅ Cấu hình environment

### Option 2: One-liner từ GitHub

**Clone + Install + Run (3 lệnh):**

```bash
# 1. Clone repository
git clone https://github.com/pettoan/api.git
cd api

# 2. Chạy install script
bash install.sh

# 3. Chạy ứng dụng
bash run.sh
```

**Hoặc tất cả trong 1 lệnh:**

```bash
git clone https://github.com/pettoan/api.git && cd api && bash install.sh && bash run.sh
```

### Option 3: Download + Install

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/pettoan/api/main/quick-install.sh)
```

---

## 📋 Yêu cầu Hệ thống

- Python 3.8+
- Git
- pip
- 100MB disk space

## 🔍 Chi tiết Installation

### Bước 1: Clone Repository

```bash
git clone https://github.com/pettoan/api.git
cd api
```

### Bước 2: Chạy Installation Script

```bash
bash install.sh
```

Script sẽ:

```
========================================
🚀 REST API Installation
=========================================

ℹ️ Kiểm tra yêu cầu...
✅ Python 3.11.2
✅ Git 2.43.0

========================================
📦 Bước 1: Tạo Virtual Environment
=========================================
ℹ️ Tạo virtual environment...
✅ Virtual environment tạo thành công

========================================
🐍 Bước 2: Kích hoạt Virtual Environment
=========================================
✅ Virtual environment activated

========================================
📚 Bước 3: Cài đặt Dependencies
=========================================
ℹ️ Cài đặt packages từ requirements.txt...
✅ Dependencies cài đặt xong

========================================
🗄️ Bước 4: Tạo Database
=========================================
ℹ️ Tạo database SQLite...
✅ Database tạo thành công

========================================
⚙️ Bước 5: Cấu hình Environment
=========================================
✅ File .env tạo thành công

========================================
✨ Cài đặt hoàn tất!
=========================================
```

### Bước 3: Chạy Ứng dụng

```bash
# Cách 1 (Nhanh nhất - tự động activate venv)
bash run.sh

# Cách 2 (Manual - activate venv)
source venv/bin/activate
uvicorn main:app --reload

# Cách 3 (Python trực tiếp)
source venv/bin/activate
python main.py
```

### Bước 4: Truy cập API

- **API**: http://localhost:8000
- **Swagger**: http://localhost:8000/docs
- **ReDoc**: http://localhost:8000/redoc
- **Health**: http://localhost:8000/health

---

## 🎯 Installation Profiles

### Development (Mặc định)

```bash
bash install.sh
```

Tạo:
- `venv/` - Virtual environment
- `app.db` - SQLite database
- `.env` - Environment file
- Tất cả dependencies

### Production (VPS)

```bash
# 1. Upload code lên VPS
scp -r . user@vps-ip:/home/appuser/api

# 2. SSH vào VPS
ssh user@vps-ip

# 3. Chạy install
cd /home/appuser/api
bash install.sh

# 4. Cấu hình Supervisor/Nginx
bash deploy.sh your-domain.com
```

---

## ✅ Verify Installation

### 1. Check Python Version

```bash
python3 --version
# Output: Python 3.8+
```

### 2. Check Virtual Environment

```bash
source venv/bin/activate
which python
# Output: /path/to/venv/bin/python
```

### 3. Check Dependencies

```bash
source venv/bin/activate
pip list
```

### 4. Check Database

```bash
ls -la app.db
# Output: -rw-r--r-- ... app.db
```

### 5. Check API

```bash
# Terminal 1
bash run.sh

# Terminal 2 (new)
curl http://localhost:8000/health
# Output: {"status":"ok","message":"API đang chạy"}
```

---

## 🆘 Troubleshooting

### Error: Python3 not found

```bash
# Ubuntu/Debian
sudo apt install python3 python3-pip python3-venv

# macOS
brew install python3

# Windows
# Download từ https://www.python.org/downloads/
```

### Error: Git not found

```bash
# Ubuntu/Debian
sudo apt install git

# macOS
brew install git

# Windows
# Download từ https://git-scm.com/
```

### Error: Permission denied

```bash
chmod +x install.sh
chmod +x run.sh
bash install.sh
```

### Error: Virtual environment fails

```bash
# Delete và tạo lại
rm -rf venv
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
```

### Error: ModuleNotFoundError

```bash
# Đảm bảo virtual environment activated
source venv/bin/activate

# Cài lại dependencies
pip install -r requirements.txt
```

### Error: Port 8000 already in use

```bash
# Xem process sử dụng port
lsof -i :8000

# Kill process
kill -9 <PID>

# Hoặc chạy ở port khác
uvicorn main:app --port 8001
```

---

## 🔧 Advanced Setup

### Cấu hình Custom

Edit `.env`:

```bash
nano .env
```

Có sẵn:

```
ENVIRONMENT=development
DEBUG=true
GITHUB_WEBHOOK_SECRET=your-secret
```

### Upgrade Dependencies

```bash
source venv/bin/activate
pip install --upgrade -r requirements.txt
```

### Backup Database

```bash
cp app.db app.db.backup
```

### Reset Database

```bash
rm app.db
python3 -c "from database import engine, Base; from models import Item; Base.metadata.create_all(bind=engine)"
```

---

## 📦 Uninstall

```bash
# Deactivate virtual environment
deactivate

# Delete thư mục
rm -rf venv app.db .env

# Hoặc delete toàn bộ project
cd ..
rm -rf api
```

---

## 🆙 Update

### Update code

```bash
git pull origin main
```

### Update dependencies

```bash
source venv/bin/activate
pip install -r requirements.txt --upgrade
```

### Restart application

```bash
# Kill terminal hiện tại (Ctrl+C)
# Chạy lại
bash run.sh
```

---

## 📚 Next Steps

1. **Thay đổi code**: Edit `main.py`, `models.py`, etc.
2. **Tạo endpoint mới**: Thêm routes trong `main.py`
3. **Triển khai VPS**: Xem [DEPLOYMENT.md](DEPLOYMENT.md)
4. **Auto-update**: Xem [AUTO_UPDATE.md](AUTO_UPDATE.md)

---

## 💡 Tips

- Luôn activate virtual environment: `source venv/bin/activate`
- Luôn cài dependencies: `pip install -r requirements.txt`
- Backup database thường xuyên
- Kiểm tra logs khi có error

---

## 📞 Support

- 📖 Xem README.md
- 🚀 Xem DEPLOYMENT.md
- 🔄 Xem AUTO_UPDATE.md

---

**Happy Coding! 🚀**
