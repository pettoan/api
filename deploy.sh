#!/bin/bash

# Script triển khai REST API trên VPS
# Sử dụng: bash deploy.sh

set -e

echo "========================================="
echo "🚀 Triển khai REST API trên VPS"
echo "========================================="

# Cấu hình
DOMAIN=${1:-"your-domain.com"}
APP_USER="appuser"
APP_DIR="/home/$APP_USER/api"
VENV_DIR="$APP_DIR/venv"

echo "📝 Thông tin triển khai:"
echo "  - Domain: $DOMAIN"
echo "  - User: $APP_USER"
echo "  - Thư mục: $APP_DIR"
echo ""

# Bước 1: Cập nhật hệ thống
echo "📦 Bước 1: Cập nhật hệ thống..."
sudo apt update && sudo apt upgrade -y
sudo apt install -y python3 python3-pip python3-venv git curl nginx supervisor certbot python3-certbot-nginx

# Bước 2: Tạo user
echo "👤 Bước 2: Tạo user $APP_USER..."
if ! id "$APP_USER" &>/dev/null; then
    sudo useradd -m -s /bin/bash $APP_USER
    echo "   ✅ User $APP_USER tạo thành công"
else
    echo "   ℹ️ User $APP_USER đã tồn tại"
fi

# Bước 3: Chuẩn bị thư mục
echo "📁 Bước 3: Chuẩn bị thư mục..."
sudo mkdir -p $APP_DIR
sudo chown -R $APP_USER:$APP_USER $APP_DIR

# Bước 4: Clone hoặc update code
echo "📥 Bước 4: Update code..."
if [ -d "$APP_DIR/.git" ]; then
    sudo -u $APP_USER bash -c "cd $APP_DIR && git pull origin main"
    echo "   ✅ Code updated"
else
    echo "   ℹ️ Repository chưa clone. Hãy clone thủ công:"
    echo "      git clone <your-repo-url> $APP_DIR"
fi

# Bước 5: Tạo Virtual Environment
echo "🐍 Bước 5: Tạo Virtual Environment..."
if [ ! -d "$VENV_DIR" ]; then
    sudo -u $APP_USER bash -c "cd $APP_DIR && python3 -m venv venv"
    echo "   ✅ Virtual Environment tạo thành công"
else
    echo "   ℹ️ Virtual Environment đã tồn tại"
fi

# Bước 6: Cài đặt dependencies
echo "📚 Bước 6: Cài đặt dependencies..."
sudo -u $APP_USER bash -c "cd $APP_DIR && $VENV_DIR/bin/pip install -r requirements.txt"

# Bước 7: Cấu hình Supervisor
echo "⚙️ Bước 7: Cấu hình Supervisor..."
sudo tee /etc/supervisor/conf.d/api.conf > /dev/null <<EOF
[program:fastapi-api]
command=$VENV_DIR/bin/uvicorn main:app --host 0.0.0.0 --port 8000
directory=$APP_DIR
user=$APP_USER
autostart=true
autorestart=true
redirect_stderr=true
stdout_logfile=/var/log/api.log
environment=PATH="$VENV_DIR/bin"
EOF

sudo systemctl restart supervisor
sudo supervisorctl reread
sudo supervisorctl update
echo "   ✅ Supervisor cấu hình thành công"

# Bước 8: Cấu hình Nginx
echo "🌐 Bước 8: Cấu hình Nginx..."
sudo tee /etc/nginx/sites-available/api > /dev/null <<'EOF'
server {
    listen 80;
    server_name DOMAIN;
    return 301 https://$server_name$request_uri;
}

server {
    listen 443 ssl http2;
    server_name DOMAIN;
    
    ssl_certificate /etc/letsencrypt/live/DOMAIN/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/DOMAIN/privkey.pem;
    
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_ciphers HIGH:!aNULL:!MD5;
    ssl_prefer_server_ciphers on;
    
    access_log /var/log/nginx/api_access.log;
    error_log /var/log/nginx/api_error.log;
    
    location / {
        proxy_pass http://127.0.0.1:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
    }
    
    location ~* \.(jpg|jpeg|png|gif|ico|css|js)$ {
        expires 365d;
        add_header Cache-Control "public, immutable";
    }
}
EOF

# Thay thế domain
sudo sed -i "s/DOMAIN/$DOMAIN/g" /etc/nginx/sites-available/api

# Bật site
if [ ! -L /etc/nginx/sites-enabled/api ]; then
    sudo ln -s /etc/nginx/sites-available/api /etc/nginx/sites-enabled/
fi

sudo nginx -t
sudo systemctl restart nginx
echo "   ✅ Nginx cấu hình thành công"

# Bước 9: Cấu hình SSL
echo "🔒 Bước 9: Cấu hình SSL..."
if [ ! -d "/etc/letsencrypt/live/$DOMAIN" ]; then
    echo "   ⏳ Lấy SSL Certificate từ Let's Encrypt..."
    sudo certbot certonly --nginx -d $DOMAIN -d www.$DOMAIN --non-interactive --agree-tos --email admin@$DOMAIN
    sudo systemctl restart nginx
    echo "   ✅ SSL Certificate tạo thành công"
else
    echo "   ℹ️ SSL Certificate đã tồn tại"
fi

sudo systemctl enable certbot.timer
sudo systemctl start certbot.timer

# Bước 10: Cấu hình Firewall
echo "🔥 Bước 10: Cấu hình Firewall..."
sudo ufw enable <<< y
sudo ufw allow 22/tcp
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
echo "   ✅ Firewall cấu hình thành công"

echo ""
echo "========================================="
echo "✅ Triển khai hoàn tất!"
echo "========================================="
echo ""
echo "📊 Thông tin hữu ích:"
echo "  - API: https://$DOMAIN"
echo "  - Swagger: https://$DOMAIN/docs"
echo "  - Health: https://$DOMAIN/health"
echo ""
echo "🛠️ Các lệnh hữu ích:"
echo "  - Kiểm tra status: sudo supervisorctl status"
echo "  - Xem logs: sudo tail -f /var/log/api.log"
echo "  - Restart: sudo supervisorctl restart fastapi-api"
echo "  - Kiểm tra Nginx: sudo nginx -t"
echo ""
