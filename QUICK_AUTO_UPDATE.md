# 🚀 Quick Start: Auto-Update từ GitHub

Hướng dẫn nhanh cấu hình webhook tự động cập nhật.

## 📝 Bước 1: Chuẩn bị trên GitHub

1. Vào repository Settings → Webhooks
2. Click "Add webhook"
3. Điền:
   - **Payload URL**: `https://your-domain.com/webhook/github`
   - **Content type**: `application/json`
   - **Secret**: Tạo một mật khẩu ngẫu nhiên (VD: `abc123xyz789`)
   - **Events**: `Just the push event`
   - Click "Add webhook"

## 🖥️ Bước 2: Cấu hình VPS

### 2.1 Cấp quyền cho script

```bash
sudo chmod +x /home/appuser/api/update.sh
```

### 2.2 Thêm permission cho appuser

```bash
sudo visudo
```

Thêm dòng này ở cuối:

```
appuser ALL=(ALL) NOPASSWD: /usr/bin/supervisorctl
```

Ấn `Ctrl+X`, `Y`, `Enter` để save.

### 2.3 Cấu hình Supervisor để load secret

```bash
sudo nano /etc/supervisor/conf.d/api.conf
```

Cập nhật dòng `environment=`:

```ini
environment=PATH="/home/appuser/api/venv/bin",GITHUB_WEBHOOK_SECRET="abc123xyz789"
```

Thay `abc123xyz789` bằng secret thực tế của bạn.

### 2.4 Restart Supervisor

```bash
sudo supervisorctl reread
sudo supervisorctl update
sudo supervisorctl restart fastapi-api
```

## ✅ Bước 3: Kiểm tra

```bash
# 1. SSH vào VPS
ssh user@your-vps-ip

# 2. Check status
sudo supervisorctl status fastapi-api

# 3. Push code lên GitHub
git add .
git commit -m "Test webhook"
git push origin main

# 4. Xem logs (mở terminal khác)
ssh user@your-vps-ip "sudo tail -f /var/log/api_deploy.log"
```

Bạn sẽ thấy logs cập nhật tự động khi push code!

## 🧪 Test Manual (Optional)

```bash
# Trên VPS
curl -X POST https://your-domain.com/webhook/github \
  -H "Content-Type: application/json" \
  -H "X-GitHub-Event: push" \
  -d '{
    "ref": "refs/heads/main",
    "repository": {"name": "api"},
    "pusher": {"name": "test"}
  }'
```

## 📊 Monitoring

```bash
# Xem logs update
sudo tail -f /var/log/api_deploy.log

# Xem logs ứng dụng
sudo tail -f /var/log/api.log

# Check GitHub webhook deliveries
# Vào GitHub → Repo Settings → Webhooks → Recent Deliveries
```

## 🆘 Troubleshooting

### Webhook không trigger
- Kiểm tra Payload URL có đúng không
- Kiểm tra GitHub webhook deliveries

### Update fail
```bash
sudo tail -f /var/log/api_deploy.log
sudo tail -f /var/log/api.log
```

### Permission denied
```bash
sudo chmod +x /home/appuser/api/update.sh
sudo visudo  # Thêm appuser quyền supervisorctl
```

## 💡 Tips

- Secret không cần lưu ở GitHub (chỉ ở VPS)
- Chỉ trigger khi push đến branch `main`
- Logs được lưu tại `/var/log/api_deploy.log`
- Mỗi push sẽ tự động: `git pull` → `pip install` → `restart app`

## 📖 Tài liệu đầy đủ

Xem [AUTO_UPDATE.md](AUTO_UPDATE.md) để chi tiết hơn.
