from fastapi import FastAPI
from .routers import auth, ai, users

app = FastAPI(
    title="WellAlign API",
    description="Бэкенд для мобильного приложения-экосистемы WellAlign",
    version="1.0.0"
)

app.include_router(auth.router)
app.include_router(ai.router)
app.include_router(users.router)


@app.get("/")
def read_root():
    return {"message": "Сервер WellAlign успешно запущен и готов к работе!"}
