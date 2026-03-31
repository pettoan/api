#!/bin/bash

# 🚀 Installation Script
# Cài đặt toàn bộ ứng dụng chỉ bằng một lệnh

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Functions
print_header() {
    echo -e "${BLUE}=========================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}=========================================${NC}"
}

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

print_info() {
    echo -e "${YELLOW}ℹ️ $1${NC}"
}

# Kiểm tra Python
check_python() {
    if ! command -v python3 &> /dev/null; then
        print_error "Python3 không được cài đặt"
        echo "Cài đặt Python3 trước khi chạy script này"
        exit 1
    fi
    python_version=$(python3 --version | awk '{print $2}')
    print_success "Python $python_version"
}

# Kiểm tra Git
check_git() {
    if ! command -v git &> /dev/null; then
        print_error "Git không được cài đặt"
        echo "Cài đặt Git trước khi chạy script này"
        exit 1
    fi
    print_success "Git $(git --version | awk '{print $3}')"
}

# Main installation
main() {
    print_header "🚀 REST API Installation"
    echo ""
    
    # Kiểm tra yêu cầu
    print_info "Kiểm tra yêu cầu..."
    check_python
    check_git
    echo ""
    
    # Lấy thư mục script
    SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
    cd "$SCRIPT_DIR"
    
    print_info "Thư mục cài đặt: $SCRIPT_DIR"
    echo ""
    
    # 1. Tạo Virtual Environment
    print_header "📦 Bước 1: Tạo Virtual Environment"
    
    if [ ! -d "venv" ]; then
        print_info "Tạo virtual environment..."
        python3 -m venv venv
        print_success "Virtual environment tạo thành công"
    else
        print_info "Virtual environment đã tồn tại"
    fi
    echo ""
    
    # 2. Kích hoạt Virtual Environment
    print_header "🐍 Bước 2: Kích hoạt Virtual Environment"
    source venv/bin/activate
    print_success "Virtual environment activated"
    echo ""
    
    # 3. Cài đặt Dependencies
    print_header "📚 Bước 3: Cài đặt Dependencies"
    print_info "Cài đặt packages từ requirements.txt..."
    pip install -q --upgrade pip
    pip install -q -r requirements.txt
    print_success "Dependencies cài đặt xong"
    echo ""
    
    # 4. Tạo Database
    print_header "🗄️ Bước 4: Tạo Database"
    if [ ! -f "app.db" ]; then
        print_info "Tạo database SQLite..."
        python3 -c "
from database import engine, Base
from models import Item
Base.metadata.create_all(bind=engine)
print('Database tạo thành công')
"
        print_success "Database tạo thành công"
    else
        print_info "Database đã tồn tại"
    fi
    echo ""
    
    # 5. Tạo .env (nếu chưa có)
    print_header "⚙️ Bước 5: Cấu hình Environment"
    if [ ! -f ".env" ]; then
        print_info "Tạo file .env..."
        cp .env.example .env 2>/dev/null || {
            cat > .env <<EOF
# Environment Configuration
ENVIRONMENT=development
DEBUG=true
EOF
        }
        print_success "File .env tạo thành công"
    else
        print_info "File .env đã tồn tại"
    fi
    echo ""
    
    # 6. Kiểm tra health
    print_header "🏥 Bước 6: Health Check"
    print_info "Đang kiểm tra application..."
    
    timeout 5 python3 -c "
from main import app
print('✅ Application imports successfully')
" 2>/dev/null || print_error "Có lỗi khi import application"
    echo ""
    
    # Success
    print_header "✨ Cài đặt hoàn tất!"
    echo ""
    echo -e "${GREEN}Bạn đã sẵn sàng chạy ứng dụng!${NC}"
    echo ""
    echo -e "${YELLOW}Để chạy ứng dụng:${NC}"
    echo ""
    echo -e "  ${BLUE}Cách 1 (Nhanh nhất):${NC}"
    echo "    bash run.sh"
    echo ""
    echo -e "  ${BLUE}Cách 2 (Uvicorn):${NC}"
    echo "    source venv/bin/activate"
    echo "    uvicorn main:app --reload"
    echo ""
    echo -e "  ${BLUE}Cách 3 (Python trực tiếp):${NC}"
    echo "    source venv/bin/activate"
    echo "    python main.py"
    echo ""
    
    echo -e "${YELLOW}Sau khi chạy, truy cập:${NC}"
    echo "  - API: http://localhost:8000"
    echo "  - Swagger: http://localhost:8000/docs"
    echo "  - ReDoc: http://localhost:8000/redoc"
    echo ""
    
    echo -e "${YELLOW}Tài liệu:${NC}"
    echo "  - Hướng dẫn chính: README.md"
    echo "  - Triển khai VPS: DEPLOYMENT.md"
    echo "  - Auto-update: AUTO_UPDATE.md"
    echo ""
}

# Chạy main
main
