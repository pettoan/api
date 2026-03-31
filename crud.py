from sqlalchemy.orm import Session
from models import Item as ItemModel
from schemas import ItemCreate, ItemUpdate

# Lấy tất cả items
def get_items(db: Session, skip: int = 0, limit: int = 100):
    return db.query(ItemModel).offset(skip).limit(limit).all()

# Lấy item theo id
def get_item(db: Session, item_id: int):
    return db.query(ItemModel).filter(ItemModel.id == item_id).first()

# Tạo item mới
def create_item(db: Session, item: ItemCreate):
    db_item = ItemModel(**item.model_dump())
    db.add(db_item)
    db.commit()
    db.refresh(db_item)
    return db_item

# Cập nhật item
def update_item(db: Session, item_id: int, item_update: ItemUpdate):
    db_item = db.query(ItemModel).filter(ItemModel.id == item_id).first()
    if not db_item:
        return None
    
    update_data = item_update.model_dump(exclude_unset=True)
    for key, value in update_data.items():
        setattr(db_item, key, value)
    
    db.add(db_item)
    db.commit()
    db.refresh(db_item)
    return db_item

# Xóa item
def delete_item(db: Session, item_id: int):
    db_item = db.query(ItemModel).filter(ItemModel.id == item_id).first()
    if db_item:
        db.delete(db_item)
        db.commit()
        return True
    return False
