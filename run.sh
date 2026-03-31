#!/bin/bash

# Script nhanh để chạy ứng dụng locally
# Sử dụng: bash run.sh

# Tạo virtual environment nếu chưa có
if [ ! -d "venv" ]; then
    echo "📦 Tạo virtual environment..."
    python3 -m venv venv
fi

# Kích hoạt virtual environment
source venv/bin/activate

# Cài đặt dependencies
echo "📚 Cài đặt dependencies..."
pip install -q -r requirements.txt

# Chạy ứng dụng
echo "🚀 Khởi động ứng dụng..."
echo ""
echo "API đang chạy tại: http://localhost:8000"
echo "Swagger UI: http://localhost:8000/docs"
echo "ReDoc: http://localhost:8000/redoc"
echo ""

uvicorn main:app --reload
