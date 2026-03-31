# 👋 START HERE!

Chào mừng đến dự án **REST API**!

Bạn đang ở đúng chỗ. Hãy bắt đầu từ đây. 👇

---

## 🚀 ONE-LINER INSTALLATION

**Chỉ cần copy-paste một lệnh duy nhất:**

```bash
bash install.sh && bash run.sh
```

**Xong! API đang chạy tại http://localhost:8000** ✨

---

## 📚 Hướng dẫn đầu tiên

### 1. **Tạo thư mục & clone project**

```bash
# Option A: Clone từ GitHub
git clone https://github.com/pettoan/api.git
cd api

# Option B: Nếu đã có folder
cd /path/to/api
```

### 2. **Chạy một lệnh cài đặt**

```bash
bash install.sh
```

Script sẽ tự động:
- ✅ Kiểm tra Python & Git
- ✅ Tạo virtual environment
- ✅ Cài đặt tất cả dependencies
- ✅ Tạo database
- ✅ Cấu hình environment

### 3. **Chạy ứng dụng**

```bash
bash run.sh
```

Hoặc nếu muốn chạy trực tiếp:

```bash
source venv/bin/activate
uvicorn main:app --reload
```

### 4. **Truy cập API**

Mở browser và truy cập:

| URL | Mục đích |
|-----|---------|
| http://localhost:8000 | API Root |
| http://localhost:8000/docs | **Swagger UI** (test endpoints) |
| http://localhost:8000/redoc | ReDoc Documentation |
| http://localhost:8000/health | Health check |

---

## 🧪 Test API

### Cách 1: Swagger UI (Dễ nhất)

1. Mở http://localhost:8000/docs
2. Click "Try it out"
3. Click "Execute"

### Cách 2: Curl

```bash
# Health check
curl http://localhost:8000/health

# Lấy danh sách items
curl http://localhost:8000/items

# Tạo item mới
curl -X POST http://localhost:8000/items \
  -H "Content-Type: application/json" \
  -d '{"title":"Learn FastAPI"}'
```

### Cách 3: Python

```python
import requests

# Health check
resp = requests.get("http://localhost:8000/health")
print(resp.json())

# Tạo item
data = {"title": "Learn FastAPI", "description": "Study FastAPI"}
resp = requests.post("http://localhost:8000/items", json=data)
print(resp.json())
```

---

## ❓ Câu hỏi thường gặp

### Q: Port 8000 đã được sử dụng?

```bash
# Chạy ở port khác
uvicorn main:app --port 8001
```

### Q: Virtual environment không hoạt động?

```bash
# Delete và tạo lại
rm -rf venv
bash install.sh
```

### Q: Quên activate virtual environment?

```bash
source venv/bin/activate
```

### Q: Cách dừng ứng dụng?

```
Nhấn Ctrl+C trong terminal
```

### Q: Cách restart ứng dụng?

```bash
# Nhấn Ctrl+C
# Chạy lại
bash run.sh
```

---

## 📚 Tài liệu khác

- **[QUICKSTART.md](QUICKSTART.md)** - Cài đặt 30 giây (multiple options)
- **[INSTALLATION.md](INSTALLATION.md)** - Chi tiết cài đặt & troubleshooting
- **[README.md](README.md)** - Tài liệu chính
- **[DEPLOYMENT.md](DEPLOYMENT.md)** - Triển khai lên VPS
- **[AUTO_UPDATE.md](AUTO_UPDATE.md)** - Auto-update từ GitHub
- **[DOCS.md](DOCS.md)** - Tất cả tài liệu

---

## 🎯 Bước tiếp theo

### Sau khi cài đặt xong:

- [ ] Truy cập Swagger UI (http://localhost:8000/docs)
- [ ] Test các endpoints
- [ ] Đọc [README.md](README.md) để hiểu cấu trúc
- [ ] Sửa code và thực nghiệm
- [ ] Nếu muốn triển khai: Xem [DEPLOYMENT.md](DEPLOYMENT.md)

---

## 💡 Tips & Tricks

### 1. Auto-reload khi sửa code

```bash
# Đã enabled mặc định trong run.sh
bash run.sh
# Sửa code → tự động reload
```

### 2. Swagger UI cho testing

```
http://localhost:8000/docs
```

Rất hữu ích để test endpoints trước khi viết client code.

### 3. Backup database

```bash
cp app.db app.db.backup
```

### 4. Reset database

```bash
rm app.db
python3 -c "from database import engine, Base; from models import Item; Base.metadata.create_all(bind=engine)"
```

---

## 🚀 Ready?

**Chạy ngay!**

```bash
bash install.sh && bash run.sh
```

---

## 🆘 Cần giúp?

1. Kiểm tra [INSTALLATION.md](INSTALLATION.md#-troubleshooting)
2. Xem logs: `tail -f /var/log/api.log`
3. Kiểm tra Python/Git: `python3 --version` & `git --version`

---

## 📞 Next Steps

| Mục tiêu | Link |
|---------|------|
| **Triển khai VPS** | [DEPLOYMENT.md](DEPLOYMENT.md) |
| **Auto-update GitHub** | [AUTO_UPDATE.md](AUTO_UPDATE.md) |
| **API Documentation** | [README.md](README.md) |
| **Tất cả tài liệu** | [DOCS.md](DOCS.md) |

---

**Happy Coding! 🎉**

## ⚡ Quick Reference

```bash
# Setup (chỉ cần 1 lần)
bash install.sh

# Run
bash run.sh

# Stop
Ctrl+C

# Restart
bash run.sh

# Access
http://localhost:8000/docs
```

---

**Hãy bắt đầu ngay! 🚀**
