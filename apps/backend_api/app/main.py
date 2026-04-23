from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.api.v1.predict import router as predict_router
from app.services.prediction_service import load_model


@asynccontextmanager
async def lifespan(app: FastAPI):
    """Memuat model AI ke memori saat server pertama kali menyala."""
    load_model()
    yield


app = FastAPI(
    title="Central Melon AI Engine",
    description="API untuk klasifikasi penyakit daun melon Inthanon",
    version="1.0.0",
    lifespan=lifespan,
)

# Izinkan aplikasi luar (Flutter/Next.js) untuk menembak API ini
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Daftarkan router prediksi
app.include_router(predict_router, prefix="/api/v1", tags=["Prediction"])


@app.get("/health")
async def health_check():
    return {"status": "Central Melon AI Engine is running"}


@app.get("/")
def home():
    return {
        "message": "Central Melon AI Engine sedang berjalan. Gunakan endpoint /api/v1/predict untuk memprediksi."
    }
