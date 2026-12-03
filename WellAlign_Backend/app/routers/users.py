from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from pydantic import BaseModel
from typing import Optional

from .. import models
from ..database import get_db
from .auth import get_current_user

router = APIRouter(prefix="/users", tags=["Пользователи"])

class ProfileUpdate(BaseModel):
    first_name: Optional[str] = None
    last_name: Optional[str] = None
    height: Optional[float] = None
    weight: Optional[float] = None

@router.get("/me")
def get_my_profile(
    db: Session = Depends(get_db), 
    current_user: models.User = Depends(get_current_user)
):
    """Получить данные текущего пользователя и его профиль"""
    profile = db.query(models.ClientProfile).filter(models.ClientProfile.user_id == current_user.id).first()
    
    return {
        "id": current_user.id,
        "email": current_user.email,
        "role": current_user.role,
        "profile": {
            "first_name": profile.first_name if profile else "",
            "last_name": profile.last_name if profile else "",
            "height": profile.height if profile else None,
            "weight": profile.weight if profile else None,
        }
    }

@router.put("/me")
def update_my_profile(
    profile_data: ProfileUpdate,
    db: Session = Depends(get_db),
    current_user: models.User = Depends(get_current_user)
):
    """Обновить или создать антропометрические данные"""
    profile = db.query(models.ClientProfile).filter(models.ClientProfile.user_id == current_user.id).first()
    
    if not profile:
        profile = models.ClientProfile(
            user_id=current_user.id,
            first_name="",
            last_name=""
        )
        db.add(profile)

    if profile_data.first_name is not None: profile.first_name = profile_data.first_name
    if profile_data.last_name is not None: profile.last_name = profile_data.last_name
    if profile_data.height is not None: profile.height = profile_data.height
    if profile_data.weight is not None: profile.weight = profile_data.weight

    db.commit()
    return {"message": "Профиль успешно обновлен"}