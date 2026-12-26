import os # <--- Добавить это наверх
from fastapi import FastAPI
# ... ваши остальные импорты ...

app = FastAPI()

# --- Добавляем этот блок ---
YANDEX_KEY = os.getenv("YANDEX_MAPS_API_KEY")

@app.get("/api/config")
def get_config():
    """Отдает фронтенду публичные настройки (включая API-ключ Яндекса)"""
    return {"yandexApiKey": YANDEX_KEY}
# --------------------------

@app.get("/pr_cbs_map")
def get_libraries():
    # ... тут ваш старый код, который отдает библиотеки ...