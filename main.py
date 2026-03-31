from fastapi import FastAPI, Depends, HTTPException, Query, Header
from sqlalchemy.orm import Session
from database import engine, get_db, Base
from models import Item as ItemModel
from schemas import Item, ItemCreate, ItemUpdate
from pydantic import BaseModel
import crud
import subprocess
import hmac
import hashlib
import os
from typing import Optional
from pathlib import Path

# Load .env file nếu tồn tại
env_path = Path(__file__).parent / ".env"
if env_path.exists():
    from dotenv import load_dotenv
    load_dotenv(env_path)

# Tạo các bảng
Base.metadata.create_all(bind=engine)

# Khởi tạo ứng dụng FastAPI
app = FastAPI(
    title="REST API",
    description="API đơn giản sử dụng FastAPI và SQLite",
    version="1.0.0"
)

# ============ HEALTH CHECK ============
@app.get("/health", tags=["Health"])
async def health_check():
    """Kiểm tra trạng thái ứng dụng"""
    return {"status": "ok", "message": "API đang chạy"}

# ============ ITEMS ENDPOINTS ============

@app.get("/items", response_model=list[Item], tags=["Items"])
async def list_items(
    skip: int = Query(0, ge=0),
    limit: int = Query(100, ge=1, le=100),
    db: Session = Depends(get_db)
):
    """Lấy danh sách tất cả items"""
    items = crud.get_items(db, skip=skip, limit=limit)
    return items

@app.get("/items/{item_id}", response_model=Item, tags=["Items"])
async def get_item(item_id: int, db: Session = Depends(get_db)):
    """Lấy item theo ID"""
    db_item = crud.get_item(db, item_id=item_id)
    if not db_item:
        raise HTTPException(status_code=404, detail="Item không tìm thấy")
    return db_item

@app.post("/items", response_model=Item, status_code=201, tags=["Items"])
async def create_item(item: ItemCreate, db: Session = Depends(get_db)):
    """Tạo item mới"""
    return crud.create_item(db, item=item)

@app.put("/items/{item_id}", response_model=Item, tags=["Items"])
async def update_item(
    item_id: int,
    item_update: ItemUpdate,
    db: Session = Depends(get_db)
):
    """Cập nhật item"""
    db_item = crud.update_item(db, item_id=item_id, item_update=item_update)
    if not db_item:
        raise HTTPException(status_code=404, detail="Item không tìm thấy")
    return db_item

@app.delete("/items/{item_id}", status_code=204, tags=["Items"])
async def delete_item(item_id: int, db: Session = Depends(get_db)):
    """Xóa item"""
    success = crud.delete_item(db, item_id=item_id)
    if not success:
        raise HTTPException(status_code=404, detail="Item không tìm thấy")
    return None

# ============ STATISTICS ============

@app.get("/statistics", tags=["Statistics"])
async def get_statistics(db: Session = Depends(get_db)):
    """Lấy thống kê"""
    total_items = db.query(ItemModel).count()
    completed_items = db.query(ItemModel).filter(ItemModel.completed == True).count()
    pending_items = total_items - completed_items
    
    return {
        "total_items": total_items,
        "completed_items": completed_items,
        "pending_items": pending_items
    }

# ============ WEBHOOK (GitHub Auto-Update) ============

class GitHubPushEvent(BaseModel):
    """Model cho GitHub push event"""
    ref: str
    repository: dict
    pusher: dict

@app.post("/webhook/github", tags=["Webhook"])
async def github_webhook(
    event: GitHubPushEvent,
    x_github_event: Optional[str] = Header(None),
    x_hub_signature_256: Optional[str] = Header(None)
):
    """
    Webhook để nhận push events từ GitHub
    
    Khi có push code lên repository, GitHub sẽ gửi event đến endpoint này
    và ứng dụng sẽ tự động cập nhật code
    """
    
    # Kiểm tra nếu là push event
    if x_github_event != "push":
        return {"status": "ok", "message": f"Event {x_github_event} bị bỏ qua"}
    
    # Kiểm tra secret (bảo mật)
    webhook_secret = os.getenv("GITHUB_WEBHOOK_SECRET", "")
    
    if webhook_secret and x_hub_signature_256:
        # Verify signature
        payload_body = event.model_dump_json().encode('utf-8')
        signature = hmac.new(
            webhook_secret.encode('utf-8'),
            payload_body,
            hashlib.sha256
        ).hexdigest()
        expected_signature = f"sha256={signature}"
        
        if not hmac.compare_digest(expected_signature, x_hub_signature_256):
            raise HTTPException(status_code=401, detail="Invalid signature")
    
    # Kiểm tra branch
    branch = event.ref.split("/")[-1]
    if branch != "main":
        return {"status": "ok", "message": f"Branch {branch} bị bỏ qua. Chỉ update branch 'main'"}
    
    try:
        # Chạy script update
        result = subprocess.run(
            ["bash", "/home/appuser/api/update.sh"],
            capture_output=True,
            text=True,
            timeout=60
        )
        
        if result.returncode == 0:
            return {
                "status": "success",
                "message": "Code updated successfully",
                "repo": event.repository.get("name"),
                "branch": branch,
                "pusher": event.pusher.get("name")
            }
        else:
            return {
                "status": "error",
                "message": result.stderr,
                "repo": event.repository.get("name")
            }
    
    except subprocess.TimeoutExpired:
        return {
            "status": "error",
            "message": "Update timeout"
        }
    except Exception as e:
        return {
            "status": "error",
            "message": str(e)
        }

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
