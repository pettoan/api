# GitHub Auto-Update (Webhook)

Hướng dẫn cấu hình tự động cập nhật từ GitHub khi có commit push.

## 🚀 Cách 1: GitHub Webhook (Tự động)

### 1.1 Tạo GitHub Personal Token

1. Đăng nhập GitHub
2. Vào Settings → Developer settings → Personal access tokens
3. Click "Generate new token"
4. Tạo token với quyền `repo` và `admin:repo_hook`
5. Copy token (sẽ dùng sau)

### 1.2 Cấu hình Webhook trên GitHub

1. Vào Repository Settings → Webhooks
2. Click "Add webhook"
3. Cấu hình:

| Trường | Giá trị |
|-------|--------|
| **Payload URL** | `https://your-domain.com/webhook/github` |
| **Content type** | `application/json` |
| **Secret** | Tạo một mật khẩu ngẫu nhiên (lưu lại) |
| **Events** | `Just the push event` |
| **Active** | ✅ Checked |

### 1.3 Cấu hình Secret trên VPS

SSH vào VPS:

```bash
# 1. SSH vào VPS
ssh user@your-vps-ip

# 2. Tạo file .env
nano /home/appuser/api/.env
```

Thêm nội dung:

```bash
GITHUB_WEBHOOK_SECRET=your-webhook-secret
```

### 1.4 Cập nhật Supervisor để load environment variables

```bash
sudo nano /etc/supervisor/conf.d/api.conf
```

Cập nhật section `[program:fastapi-api]`:

```ini
[program:fastapi-api]
command=/home/appuser/api/venv/bin/uvicorn main:app --host 0.0.0.0 --port 8000
directory=/home/appuser/api
user=appuser
autostart=true
autorestart=true
redirect_stderr=true
stdout_logfile=/var/log/api.log
environment=PATH="/home/appuser/api/venv/bin",GITHUB_WEBHOOK_SECRET="your-webhook-secret"
```

### 1.5 Restart Supervisor

```bash
sudo supervisorctl reread
sudo supervisorctl update
sudo supervisorctl restart fastapi-api
```

### 1.6 Cấp quyền cho script update

```bash
sudo chmod +x /home/appuser/api/update.sh

# Cho phép appuser chạy supervisorctl mà không cần password
sudo visudo
```

Thêm dòng này:

```
appuser ALL=(ALL) NOPASSWD: /usr/bin/supervisorctl
```

### 1.7 Kiểm tra hoạt động

Push một commit lên GitHub:

```bash
git add .
git commit -m "Test webhook"
git push origin main
```

Xem logs:

```bash
sudo tail -f /var/log/api.log
sudo tail -f /var/log/api_deploy.log
```

---

## 📋 Cách 2: Systemd Timer (Định kỳ)

Nếu không muốn dùng webhook, có thể cập nhật định kỳ.

### 2.1 Tạo Systemd Service

```bash
sudo nano /etc/systemd/system/api-update.service
```

Thêm:

```ini
[Unit]
Description=API Update from GitHub
After=network-online.target

[Service]
Type=oneshot
User=appuser
WorkingDirectory=/home/appuser/api
ExecStart=/bin/bash /home/appuser/api/update.sh
StandardOutput=journal
StandardError=journal
```

### 2.2 Tạo Systemd Timer

```bash
sudo nano /etc/systemd/system/api-update.timer
```

Thêm:

```ini
[Unit]
Description=Run API Update Timer
Requires=api-update.service

[Timer]
# Chạy mỗi 15 phút
OnBootSec=1min
OnUnitActiveSec=15min
Persistent=true

[Install]
WantedBy=timers.target
```

### 2.3 Enable Timer

```bash
sudo systemctl daemon-reload
sudo systemctl enable api-update.timer
sudo systemctl start api-update.timer

# Kiểm tra
sudo systemctl list-timers api-update.timer
```

### 2.4 Xem logs

```bash
sudo journalctl -u api-update.service -f
```

---

## 🔄 Cách 3: Cron Job (Định kỳ)

### 3.1 Tạo cron job

```bash
sudo crontab -e
```

Thêm (chạy mỗi 30 phút):

```cron
*/30 * * * * /home/appuser/api/update.sh >> /var/log/api_cron_update.log 2>&1
```

### 3.2 Xem logs

```bash
sudo tail -f /var/log/api_cron_update.log
```

---

## ✅ Webhook Endpoints

### GitHub Push Event

```bash
POST /webhook/github
```

**Headers:**
- `X-GitHub-Event: push`
- `X-Hub-Signature-256: sha256=...`

**Body:**

```json
{
  "ref": "refs/heads/main",
  "repository": {
    "name": "api",
    "full_name": "username/api"
  },
  "pusher": {
    "name": "your-username"
  }
}
```

**Response:**

```json
{
  "status": "success",
  "message": "Code updated successfully",
  "repo": "api",
  "branch": "main",
  "pusher": "your-username"
}
```

---

## 🧪 Test Webhook

### 1. Local Testing

```bash
# Chạy locally
python main.py

# Test webhook
curl -X POST http://localhost:8000/webhook/github \
  -H "Content-Type: application/json" \
  -H "X-GitHub-Event: push" \
  -d '{
    "ref": "refs/heads/main",
    "repository": {"name": "api"},
    "pusher": {"name": "test"}
  }'
```

### 2. GitHub Webhook Delivery

Vào Repository Settings → Webhooks → Recent Deliveries để xem:
- Request body
- Response status
- Response body

### 3. VPS Testing

```bash
# SSH vào VPS
ssh user@your-vps-ip

# Test endpoint
curl -X POST https://your-domain.com/webhook/github \
  -H "Content-Type: application/json" \
  -H "X-GitHub-Event: push" \
  -d '{
    "ref": "refs/heads/main",
    "repository": {"name": "api"},
    "pusher": {"name": "test"}
  }'
```

---

## 🔒 Security

### 1. Verify Webhook Signature

GitHub sẽ gửi header `X-Hub-Signature-256` với signature HMAC-SHA256.

Code đã có xác thực signature (nếu cấu hình secret).

### 2. Chỉ Accept Push Events

Code chỉ xử lý `push` events, bỏ qua các event khác.

### 3. Chỉ Accept Branch Main

Code chỉ update khi push đến branch `main`, bỏ qua các branch khác.

### 4. Tránh Exposed Logs

```bash
# Không log sensitive info
sudo tail -f /var/log/api.log | grep -v "secret\|token\|password"
```

---

## 📊 Monitoring

### 1. Xem logs update

```bash
sudo tail -f /var/log/api_deploy.log
```

### 2. Kiểm tra application status

```bash
sudo supervisorctl status fastapi-api
```

### 3. Kiểm tra GitHub webhook deliveries

Vào GitHub → Repository Settings → Webhooks → Recent Deliveries

### 4. Health check

```bash
curl https://your-domain.com/health
curl https://your-domain.com/docs
```

---

## 🆘 Troubleshooting

### 1. Webhook không được call

- Kiểm tra Payload URL có đúng không
- Kiểm tra firewall cho phép HTTPS outbound
- Kiểm tra GitHub webhook deliveries logs

### 2. Update fail

```bash
# Xem chi tiết error
sudo tail -f /var/log/api_deploy.log
sudo tail -f /var/log/api.log
```

### 3. Permission denied

```bash
# Cấp quyền execute
sudo chmod +x /home/appuser/api/update.sh

# Cho phép appuser chạy supervisorctl
sudo visudo
# Thêm: appuser ALL=(ALL) NOPASSWD: /usr/bin/supervisorctl
```

### 4. Git pull fail

```bash
# SSH vào VPS
ssh user@your-vps-ip

# Test git pull thủ công
cd /home/appuser/api
sudo -u appuser git pull origin main
```

---

## 📝 Best Practices

1. **Luôn test locally trước**
   ```bash
   bash run.sh
   ```

2. **Commit message rõ ràng**
   ```bash
   git commit -m "Fix: Update item endpoint"
   ```

3. **Push đến main sau khi test**
   ```bash
   git push origin main
   ```

4. **Monitor logs sau khi push**
   ```bash
   sudo tail -f /var/log/api_deploy.log
   ```

5. **Backup database trước update**
   ```bash
   cp /home/appuser/api/app.db /home/appuser/api/app.db.backup
   ```

---

## 📞 Quick Commands

```bash
# SSH vào VPS
ssh user@your-vps-ip

# Restart webhook
sudo supervisorctl restart fastapi-api

# Xem webhook logs
sudo tail -f /var/log/api_deploy.log

# Manual update
sudo -u appuser bash /home/appuser/api/update.sh

# Check git status
cd /home/appuser/api && git status

# Check recent commits
cd /home/appuser/api && git log --oneline -5
```

---

## ✨ Summary

| Cách | Tự động | Thời gian | Độ phức tạp |
|-----|--------|---------|-----------|
| **Webhook** | ✅ (ngay lập tức) | Tức thì | Trung bình |
| **Systemd Timer** | ✅ (định kỳ) | Mỗi 15 phút | Dễ |
| **Cron** | ✅ (định kỳ) | Mỗi 30 phút | Dễ |
| **Manual** | ❌ | Thủ công | Dễ nhất |

**Khuyến nghị**: Sử dụng Webhook để cập nhật tức thì khi có code mới!
