from pydantic import BaseModel
from typing import Optional
from datetime import datetime

# Schema cho yêu cầu tạo/cập nhật Item
class ItemCreate(BaseModel):
    title: str
    description: Optional[str] = None
    completed: Optional[bool] = False

class ItemUpdate(BaseModel):
    title: Optional[str] = None
    description: Optional[str] = None
    completed: Optional[bool] = None

# Schema cho phản hồi Item
class Item(BaseModel):
    id: int
    title: str
    description: Optional[str] = None
    completed: bool
    created_at: datetime
    updated_at: datetime
    
    class Config:
        from_attributes = True
