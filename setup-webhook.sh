#!/bin/bash

# Script cấu hình webhook tự động

set -e

echo "========================================="
echo "🔄 Cấu hình GitHub Webhook"
echo "========================================="
echo ""

# Hỏi nhập thông tin
read -p "Nhập GitHub Webhook Secret: " WEBHOOK_SECRET

if [ -z "$WEBHOOK_SECRET" ]; then
    echo "❌ Secret không được để trống!"
    exit 1
fi

APP_DIR="/home/appuser/api"

# 1. Cấp quyền cho script
echo "📝 Bước 1: Cấp quyền cho script..."
sudo chmod +x $APP_DIR/update.sh
echo "   ✅ Done"

# 2. Tạo file .env
echo "📝 Bước 2: Tạo file .env..."
sudo tee $APP_DIR/.env > /dev/null <<EOF
GITHUB_WEBHOOK_SECRET=$WEBHOOK_SECRET
EOF

sudo chown appuser:appuser $APP_DIR/.env
sudo chmod 600 $APP_DIR/.env
echo "   ✅ Done"

# 3. Cập nhật Supervisor
echo "📝 Bước 3: Cập nhật Supervisor..."

# Backup file gốc
sudo cp /etc/supervisor/conf.d/api.conf /etc/supervisor/conf.d/api.conf.bak

# Cập nhật environment line
sudo sed -i "s|environment=PATH=.*|environment=PATH=\"/home/appuser/api/venv/bin\",GITHUB_WEBHOOK_SECRET=\"$WEBHOOK_SECRET\"|g" \
    /etc/supervisor/conf.d/api.conf

echo "   ✅ Done"

# 4. Reload Supervisor
echo "📝 Bước 4: Reload Supervisor..."
sudo supervisorctl reread
sudo supervisorctl update
sudo supervisorctl restart fastapi-api
echo "   ✅ Done"

# 5. Cấp quyền cho appuser (sudo mà không password)
echo "📝 Bước 5: Cấu hình sudo cho appuser..."

# Kiểm tra nếu line đã tồn tại
if ! sudo grep -q "appuser ALL=(ALL) NOPASSWD: /usr/bin/supervisorctl" /etc/sudoers; then
    echo "appuser ALL=(ALL) NOPASSWD: /usr/bin/supervisorctl" | sudo tee -a /etc/sudoers.d/appuser > /dev/null
    echo "   ✅ Done"
else
    echo "   ℹ️ Permission đã tồn tại"
fi

echo ""
echo "========================================="
echo "✅ Cấu hình webhook hoàn tất!"
echo "========================================="
echo ""
echo "📝 Các bước tiếp theo:"
echo "1. Vào GitHub → Repository Settings → Webhooks"
echo "2. Click 'Add webhook'"
echo "3. Điền:"
echo "   - Payload URL: https://your-domain.com/webhook/github"
echo "   - Content type: application/json"
echo "   - Secret: $WEBHOOK_SECRET"
echo "   - Events: Just the push event"
echo "   - Click 'Add webhook'"
echo ""
echo "🧪 Test: Push code lên GitHub, xem logs:"
echo "   sudo tail -f /var/log/api_deploy.log"
echo ""
