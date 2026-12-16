from fastapi import FastAPI
from prometheus_fastapi_instrumentator import Instrumentator

app = FastAPI(title="users-service")

# Эндпоинт здоровья для liveness/readiness probes
@app.get("/health")
def health():
    return {"status": "ok", "service": "users-service"}

@app.get("/users/{user_id}")
def get_user(user_id: int):
    return {"user_id": user_id, "name": f"User {user_id}"}

# Автоматический экспорт /metrics для Prometheus
Instrumentator().instrument(app).expose(app)
