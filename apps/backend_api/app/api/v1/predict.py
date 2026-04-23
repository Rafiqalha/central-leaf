from fastapi import APIRouter, File, UploadFile
from fastapi.responses import JSONResponse

from app.services.prediction_service import predict

router = APIRouter()


@router.post("/predict")
async def predict_disease(file: UploadFile = File(...)):
    """Menerima gambar daun melon dan mengembalikan prediksi penyakit dari AI."""

    # Validasi format file
    if not file.content_type or not file.content_type.startswith("image/"):
        return JSONResponse(
            status_code=400,
            content={"error": "File harus berupa gambar (JPEG/PNG)!"},
        )

    try:
        # Baca file yang diupload
        contents = await file.read()

        # Jalankan prediksi AI
        result = predict(contents)

        return {
            "status": "success",
            "filename": file.filename,
            **result,
        }

    except Exception as e:
        return JSONResponse(
            status_code=500,
            content={"error": f"Terjadi kesalahan saat memproses gambar: {str(e)}"},
        )
