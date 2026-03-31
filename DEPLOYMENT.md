# Hướng dẫn triển khai REST API trên VPS

## 📋 Yêu cầu

- VPS chạy Linux (Ubuntu 20.04+ hoặc CentOS 7+)
- Domain name hoặc IP address
- SSH access đến VPS

## 🚀 Bước 1: Chuẩn bị VPS

### 1.1 Cập nhật hệ thống

```bash
sudo apt update && sudo apt upgrade -y
```

### 1.2 Cài đặt Python và các công cụ cần thiết

```bash
sudo apt install -y python3 python3-pip python3-venv git curl nginx supervisor
```

### 1.3 Tạo user để chạy ứng dụng

```bash
sudo useradd -m -s /bin/bash appuser
sudo su - appuser
```

## 📦 Bước 2: Clone và cài đặt ứng dụng

### 2.1 Clone repository

```bash
cd /home/appuser
git clone <your-repo-url> api
cd api
```

Hoặc upload files trực tiếp:

```bash
mkdir -p /home/appuser/api
# Upload các file vào thư mục này
```

### 2.2 Tạo Virtual Environment

```bash
python3 -m venv venv
source venv/bin/activate
```

### 2.3 Cài đặt Dependencies

```bash
pip install -r requirements.txt
```

## 🔧 Bước 3: Cấu hình Supervisor (quản lý process)

### 3.1 Tạo file cấu hình Supervisor

```bash
sudo nano /etc/supervisor/conf.d/api.conf
```

Thêm nội dung:

```ini
[program:fastapi-api]
command=/home/appuser/api/venv/bin/uvicorn main:app --host 0.0.0.0 --port 8000
directory=/home/appuser/api
user=appuser
autostart=true
autorestart=true
redirect_stderr=true
stdout_logfile=/var/log/api.log
environment=PATH="/home/appuser/api/venv/bin"
```

### 3.2 Khởi động Supervisor

```bash
sudo systemctl restart supervisor
sudo supervisorctl reread
sudo supervisorctl update
sudo supervisorctl start fastapi-api
```

### 3.3 Kiểm tra trạng thái

```bash
sudo supervisorctl status fastapi-api
sudo tail -f /var/log/api.log
```

## 🌐 Bước 4: Cấu hình Nginx Reverse Proxy

### 4.1 Tạo file cấu hình Nginx

```bash
sudo nano /etc/nginx/sites-available/api
```

Thêm nội dung (thay `your-domain.com` bằng domain của bạn):

```nginx
server {
    listen 80;
    server_name your-domain.com www.your-domain.com;
    
    # Redirect to HTTPS
    return 301 https://$server_name$request_uri;
}

server {
    listen 443 ssl http2;
    server_name your-domain.com www.your-domain.com;
    
    # SSL certificates (sẽ cấu hình ở bước tiếp theo)
    ssl_certificate /etc/letsencrypt/live/your-domain.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/your-domain.com/privkey.pem;
    
    # Cấu hình SSL
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_ciphers HIGH:!aNULL:!MD5;
    ssl_prefer_server_ciphers on;
    
    # Log files
    access_log /var/log/nginx/api_access.log;
    error_log /var/log/nginx/api_error.log;
    
    # Proxy settings
    location / {
        proxy_pass http://127.0.0.1:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        
        # WebSocket support (nếu cần)
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
    }
    
    # Cache static files
    location ~* \.(jpg|jpeg|png|gif|ico|css|js)$ {
        expires 365d;
        add_header Cache-Control "public, immutable";
    }
}
```

### 4.2 Bật cấu hình Nginx

```bash
sudo ln -s /etc/nginx/sites-available/api /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl restart nginx
```

## 🔒 Bước 5: Cấu hình SSL/HTTPS với Let's Encrypt

### 5.1 Cài đặt Certbot

```bash
sudo apt install -y certbot python3-certbot-nginx
```

### 5.2 Lấy SSL Certificate

```bash
sudo certbot certonly --nginx -d your-domain.com -d www.your-domain.com
```

### 5.3 Tự động renew SSL

```bash
sudo systemctl enable certbot.timer
sudo systemctl start certbot.timer
```

## 🔐 Bước 6: Cấu hình Firewall

```bash
sudo ufw enable
sudo ufw allow 22/tcp      # SSH
sudo ufw allow 80/tcp      # HTTP
sudo ufw allow 443/tcp     # HTTPS
sudo ufw status
```

## 📊 Bước 7: Monitoring & Logging

### 7.1 Xem logs ứng dụng

```bash
sudo tail -f /var/log/api.log
```

### 7.2 Xem logs Nginx

```bash
sudo tail -f /var/log/nginx/api_access.log
sudo tail -f /var/log/nginx/api_error.log
```

### 7.3 Kiểm tra process

```bash
sudo supervisorctl status
ps aux | grep uvicorn
```

## 🔄 Bước 8: Update ứng dụng

### 8.1 Pull code mới

```bash
cd /home/appuser/api
git pull origin main
source venv/bin/activate
pip install -r requirements.txt
```

### 8.2 Restart ứng dụng

```bash
sudo supervisorctl restart fastapi-api
```

## ✅ Kiểm tra Health

```bash
# Kiểm tra endpoint health
curl https://your-domain.com/health

# Kiểm tra Swagger UI
# Truy cập https://your-domain.com/docs
```

## 🛠️ Các lệnh hữu ích

```bash
# Kiểm tra port đang sử dụng
sudo lsof -i :8000
sudo lsof -i :80
sudo lsof -i :443

# Restart Supervisor
sudo systemctl restart supervisor

# Restart Nginx
sudo systemctl restart nginx

# Xem status supervisor
sudo supervisorctl status

# Restart ứng dụng
sudo supervisorctl restart fastapi-api

# Stop ứng dụng
sudo supervisorctl stop fastapi-api

# Start ứng dụng
sudo supervisorctl start fastapi-api
```

## 📝 Notes

- Thay `your-domain.com` bằng domain thực tế của bạn
- Thay `appuser` bằng tên user bạn muốn sử dụng
- Đảm bảo database file có quyền write (chmod 775)
- Định kỳ backup database SQLite

## 🆘 Troubleshooting

### Ứng dụng không start

```bash
sudo supervisorctl tail fastapi-api stderr
```

### Nginx 502 Bad Gateway

- Kiểm tra uvicorn có đang chạy: `sudo supervisorctl status fastapi-api`
- Kiểm tra port: `sudo lsof -i :8000`
- Kiểm tra logs: `sudo tail -f /var/log/api.log`

### SSL Certificate issue

```bash
sudo certbot renew --dry-run
```

## 🎯 Checklist triển khai

- [ ] SSH vào VPS
- [ ] Cài đặt Python, pip, venv
- [ ] Clone/upload ứng dụng
- [ ] Tạo virtual environment
- [ ] Cài đặt dependencies
- [ ] Cấu hình Supervisor
- [ ] Cấu hình Nginx
- [ ] Cấu hình SSL/HTTPS
- [ ] Cấu hình Firewall
- [ ] Test endpoints
- [ ] Setup monitoring
