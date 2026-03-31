# REST API sử dụng FastAPI

Một dự án REST API hoàn chỉnh sử dụng **FastAPI** và **SQLite**.

> 👉 **[LÀM SAO ĐỂ BẮTĐẦU? → START_HERE.md](START_HERE.md)**

## ⚡ Cài đặt nhanh (30 giây)

```bash
bash install.sh && bash run.sh
```

Mở browser: http://localhost:8000/docs ✨

## 📋 Tính năng

- ✅ Tạo, đọc, cập nhật, xóa (CRUD) items
- ✅ Database SQLite
- ✅ Swagger UI tự động (`/docs`)
- ✅ ReDoc tự động (`/redoc`)
- ✅ Validation dữ liệu với Pydantic
- ✅ Error handling
- ✅ Statistics endpoint

## 🚀 Cài đặt

### ⚡ Cách nhanh nhất (Một lệnh)

```bash
bash install.sh
```

Xong! Tất cả sẽ được setup tự động.

### 📋 Yêu cầu

- Python 3.8+
- Git
- pip

### 📖 Chi tiết

Xem [INSTALLATION.md](INSTALLATION.md) để hướng dẫn chi tiết.

**3 Cách cài đặt:**

1. **Script install** (Khuyến nghị)
   ```bash
   bash install.sh
   ```

2. **One-liner từ GitHub**
   ```bash
   git clone https://github.com/pettoan/api.git && cd api && bash install.sh
   ```

3. **Manual từng bước**
   ```bash
   python3 -m venv venv
   source venv/bin/activate
   pip install -r requirements.txt
   ```

## 🏃 Chạy ứng dụng

### Cách 1: Script nhanh (khuyến nghị)

```bash
bash run.sh
```

### Cách 2: Chạy trực tiếp

```bash
python main.py
```

### Cách 3: Sử dụng uvicorn

```bash
uvicorn main:app --reload
```

Ứng dụng sẽ chạy tại `http://localhost:8000`

## 📚 API Endpoints

### Health Check
- `GET /health` - Kiểm tra trạng thái ứng dụng

### Items (CRUD)
- `GET /items` - Lấy danh sách items
- `GET /items/{id}` - Lấy item theo ID
- `POST /items` - Tạo item mới
- `PUT /items/{id}` - Cập nhật item
- `DELETE /items/{id}` - Xóa item

### Statistics
- `GET /statistics` - Lấy thống kê items

## 🎯 Documentation

👉 **[Xem tất cả tài liệu: DOCS.md](DOCS.md)**

- [QUICKSTART.md](QUICKSTART.md) - Cài đặt 30 giây
- [INSTALLATION.md](INSTALLATION.md) - Chi tiết cài đặt
- [DEPLOYMENT.md](DEPLOYMENT.md) - Triển khai VPS
- [AUTO_UPDATE.md](AUTO_UPDATE.md) - Auto-update từ GitHub

## 📁 Cấu trúc thư mục

```
.
├── main.py                # Điểm vào ứng dụng
├── models.py              # SQLAlchemy models
├── schemas.py             # Pydantic schemas
├── database.py            # Cấu hình database
├── crud.py                # CRUD operations
├── requirements.txt       # Dependencies
├── run.sh                 # Script chạy nhanh
├── deploy.sh              # Script triển khai VPS
├── nginx.conf             # Cấu hình Nginx
├── fastapi-api.service    # Systemd service file
├── .env.example           # Environment variables
├── .gitignore             # Git ignore file
├── DEPLOYMENT.md          # Hướng dẫn triển khai chi tiết
└── README.md              # This file
```

## 🛠️ Ví dụ sử dụng

### Tạo item mới

```bash
curl -X POST "http://localhost:8000/items" \
  -H "Content-Type: application/json" \
  -d '{"title": "Learn FastAPI", "description": "Study FastAPI framework"}'
```

### Lấy danh sách items

```bash
curl "http://localhost:8000/items"
```

### Cập nhật item

```bash
curl -X PUT "http://localhost:8000/items/1" \
  -H "Content-Type: application/json" \
  -d '{"completed": true}'
```

### Xóa item

```bash
curl -X DELETE "http://localhost:8000/items/1"
```

## � Triển khai trên VPS

Xem file [DEPLOYMENT.md](DEPLOYMENT.md) để hướng dẫn chi tiết.

**Cách nhanh nhất:**

```bash
# Trên VPS của bạn
bash deploy.sh your-domain.com
```

Hoặc sử dụng systemd:

```bash
sudo cp fastapi-api.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable fastapi-api
sudo systemctl start fastapi-api
```
## 🔄 Auto-Update từ GitHub

Xem file [AUTO_UPDATE.md](AUTO_UPDATE.md) để cấu hình webhook tự động cập nhật từ GitHub.

**Tính năng:**
- ✅ Webhook từ GitHub - Update tức thì khi push code
- ✅ Systemd Timer - Update định kỳ
- ✅ Cron Job - Update theo schedule
- ✅ Security - Verify GitHub webhook signature
## 📝 Ghi chú

- Database SQLite được tạo tự động tại `app.db`
- Tất cả items có timestamp created_at và updated_at
- Hỗ trợ pagination với `skip` và `limit` parameters
- Production: Sử dụng Nginx reverse proxy + Supervisor/Systemd
- SSL/HTTPS: Sử dụng Let's Encrypt (tự động với deploy.sh)

## 🛠️ Development vs Production

### Development (localhost)
```bash
bash run.sh
# hoặc
uvicorn main:app --reload
```

### Production (VPS)
```bash
# Tự động với script
bash deploy.sh your-domain.com

# Hoặc thủ công với supervisor/systemd
sudo systemctl restart fastapi-api
```

## 📞 Support

Nếu gặp vấn đề:

1. Kiểm tra logs: `tail -f /var/log/api.log`
2. Kiểm tra Nginx: `sudo nginx -t`
3. Kiểm tra process: `sudo supervisorctl status`

## 📄 License

MIT