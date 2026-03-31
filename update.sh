#!/bin/bash

# Script cập nhật và restart ứng dụng
# Được gọi từ GitHub webhook

set -e

APP_DIR="/home/appuser/api"
VENV_DIR="$APP_DIR/venv"
LOG_FILE="/var/log/api_deploy.log"

echo "[$(date '+%Y-%m-%d %H:%M:%S')] 🚀 Bắt đầu cập nhật từ GitHub..." | tee -a $LOG_FILE

cd $APP_DIR

# 1. Pull code từ GitHub
echo "[$(date '+%Y-%m-%d %H:%M:%S')] 📥 Pull code từ GitHub..." | tee -a $LOG_FILE
git fetch origin main
git reset --hard origin/main

# 2. Cài đặt dependencies mới (nếu có)
echo "[$(date '+%Y-%m-%d %H:%M:%S')] 📚 Cài đặt dependencies..." | tee -a $LOG_FILE
$VENV_DIR/bin/pip install -q -r requirements.txt

# 3. Restart ứng dụng
echo "[$(date '+%Y-%m-%d %H:%M:%S')] 🔄 Restart ứng dụng..." | tee -a $LOG_FILE
sudo supervisorctl restart fastapi-api

# 4. Kiểm tra trạng thái
sleep 2
STATUS=$(sudo supervisorctl status fastapi-api | grep -o "RUNNING\|FATAL\|BACKOFF")

if [ "$STATUS" = "RUNNING" ]; then
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] ✅ Cập nhật hoàn tất thành công!" | tee -a $LOG_FILE
    exit 0
else
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] ❌ Lỗi: Ứng dụng không chạy (Status: $STATUS)" | tee -a $LOG_FILE
    exit 1
fi
