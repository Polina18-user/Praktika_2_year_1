import os
from pathlib import Path

import psycopg
from dotenv import load_dotenv
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from psycopg.rows import dict_row

# .env лежит в корне проекта: main.py -> app/ -> backend FastAPI/ -> корень
load_dotenv(Path(__file__).resolve().parent.parent.parent / ".env")

DATABASE_URL = os.getenv("DATABASE_URL", "").strip()
YANDEX_KEY = os.getenv("YANDEX_MAPS_API_KEY", "").strip()

print(f"[startup] DATABASE_URL задан: {bool(DATABASE_URL)}")
print(f"[startup] YANDEX_KEY длина: {len(YANDEX_KEY)}, начало: {YANDEX_KEY[:8]!r}")

app = FastAPI(title="Library Map API")
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["GET"],
    allow_headers=["*"],
)


@app.get("/api/config")
def get_config():
    return {"yandexApiKey": YANDEX_KEY}


@app.get("/pr_cbs_map")
def get_libraries():
    try:
        with psycopg.connect(DATABASE_URL, row_factory=dict_row) as conn:
            with conn.cursor() as cur:
                cur.execute("""
                    SELECT id, name, latitude AS lat, longitude AS lon
                    FROM libraries
                    WHERE latitude IS NOT NULL AND longitude IS NOT NULL
                    ORDER BY name
                """)
                rows = cur.fetchall()
        return {"items": rows}
    except Exception as e:
        print("Ошибка БД:", repr(e))
        return JSONResponse(status_code=500, content={"error": str(e)})