#!/bin/bash

# 🚀 One-liner Installation
# Download & setup ứng dụng chỉ bằng một lệnh

REPO_URL="${1:-https://github.com/pettoan/api.git}"
APP_DIR="${2:-./api}"

set -e

echo "🚀 Downloading REST API..."
git clone $REPO_URL $APP_DIR
cd $APP_DIR

echo "⚙️ Running installation..."
bash install.sh

echo ""
echo "✅ Done! Your API is ready to use."
echo "Run: bash run.sh"
