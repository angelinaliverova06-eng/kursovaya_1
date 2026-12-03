from fastapi import APIRouter, Depends, HTTPException, UploadFile, File, Form
from sqlalchemy.orm import Session
import httpx
from fastapi import WebSocket, WebSocketDisconnect
import asyncio
import random

from .. import models
from ..database import get_db
from .auth import get_current_user

router = APIRouter(prefix="/ai", tags=["ИИ-Модуль"])

AI_TEAM_URL = "http://127.0.0.1:8002/v1/predict"

@router.post("/analyze")
async def analyze_exercise(
    exercise_type: str = Form(...),
    file: UploadFile = File(...),
    db: Session = Depends(get_db),
    current_user: models.User = Depends(get_current_user)
):
    """
    Мост (AI Bridge): принимает файл от мобилки и пересылает его ИИ-команде.
    """
    try:
        file_bytes = await file.read()
        files = {'image': (file.filename, file_bytes, file.content_type)}
        data = {'exercise_type': exercise_type}

        async with httpx.AsyncClient() as client:
            response = await client.post(
                AI_TEAM_URL, 
                data=data, 
                files=files,
                timeout=10.0
            )
            
            if response.status_code != 200:
                raise HTTPException(
                    status_code=response.status_code, 
                    detail=f"Ошибка от ИИ-сервиса: {response.text}"
                )

            ai_result = response.json()

            return {
                "status": "success",
                "exercise": exercise_type,
                "reps_counted": ai_result["reps"],
                "form_score": ai_result["form_score"],
                "errors_json": ai_result["errors"]
            }

    except httpx.ConnectError:
        raise HTTPException(
            status_code=503, 
            detail="Сервис ИИ временно недоступен. Попробуйте позже."
        )
    except httpx.TimeoutException:
        raise HTTPException(
            status_code=504, 
            detail="Сервис ИИ слишком долго не отвечает."
        )
@router.websocket("/ws/analyze")
async def websocket_endpoint(websocket: WebSocket):
    await websocket.accept()
    try:
        while True:

            image_bytes = await websocket.receive_bytes()

            await asyncio.sleep(0.05) 
            
            mock_result = {
                "reps_counted": random.randint(1, 20),
                "form_score": round(random.uniform(0.7, 0.99), 2),
                "status": "success"
            }
            
            await websocket.send_json(mock_result)
            
    except WebSocketDisconnect:
        print("Клиент отключился от ИИ-трекера")
    except Exception as e:
        print(f"Ошибка: {e}")        