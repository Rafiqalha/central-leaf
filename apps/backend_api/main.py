from fastapi import FastAPI, File, UploadFile
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from ultralytics import YOLO
from PIL import Image
import io

# 1. Inisialisasi Aplikasi FastAPI
app = FastAPI(
    title="Central Melon AI Engine (YOLOv8)",
    description="API untuk deteksi penyakit daun melon dengan Bounding Box",
    version="2.0.0" # Naik versi karena perombakan arsitektur!
)

# Izinkan aplikasi luar (Flutter/Next.js) untuk menembak API ini
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# 2. Memuat "Otak" YOLO ke Memori
print("🧠 Memuat model YOLOv8...")
# Ganti dengan nama file model YOLO yang baru Anda unduh
MODEL_PATH = "best.pt" 
try:
    model = YOLO(MODEL_PATH)
    print("✅ Model YOLO berhasil dimuat!")
except Exception as e:
    print(f"❌ Gagal memuat model: {e}")

# 3. Kamus Terjemahan (Vietnam -> Indonesia)
# Nama kelas Vietnam ini didapat dari log Colab Anda
TRANSLATION_MAP = {
    "benh suong mai": "Downy Mildew (Embun Bulu)",
    "benh-kham": "Mosaic Virus (Virus Mosaik)",
    "benh-phan-trang": "Powdery Mildew (Embun Tepung)",
    # Tambahkan deteksi 'healthy' jika nanti Anda pakai dataset yang ada kelas sehatnya
}

# 4. Membangun Jalur API Utama
@app.post("/api/v1/predict")
async def predict_disease(file: UploadFile = File(...)):
    try:
        # Baca file yang diupload langsung sebagai Bytes
        contents = await file.read()
        
        # Buka gambar menggunakan Pillow (Pakar Pemroses Gambar)
        img = Image.open(io.BytesIO(contents))
        
        # Eksekusi Tebakan AI YOLOv8
        # conf=0.25 artinya kita hanya peduli tebakan yang keyakinannya di atas 25%
        results = model.predict(img, conf=0.25)
        
        # Ambil hasil dari gambar pertama (karena kita hanya kirim 1 gambar)
        result = results[0]
        
        # Jika YOLO tidak menemukan penyakit apa pun di daun
        if len(result.boxes) == 0:
            return {
                "status": "success",
                "filename": file.filename,
                "prediction": "Daun Sehat",
                "confidence": "N/A",
                "message": "AI tidak mendeteksi adanya penyakit pada daun ini.",
                "detections": [] # Array kosong karena tidak ada kotak
            }
            
        # Jika YOLO menemukan penyakit, kita ekstrak data kotaknya
        # YOLO bisa menemukan LEBIH DARI SATU penyakit di satu daun!
        # Untuk MVP, kita ambil penyakit yang tebakannya paling meyakinkan (Top 1)
        
        highest_conf_box = None
        highest_conf_value = 0.0
        
        for box in result.boxes:
            conf = float(box.conf[0])
            if conf > highest_conf_value:
                highest_conf_value = conf
                highest_conf_box = box
                
        # Ekstrak data dari kotak terbaik
        # YOLO menyimpan nama kelas dalam bentuk indeks angka, kita harus ubah ke nama asli
        class_index = int(highest_conf_box.cls[0])
        original_class_name = model.names[class_index]
        
        # Terjemahkan nama kelas ke Bahasa Indonesia (jika ada di kamus, jika tidak pakai aslinya)
        translated_class_name = TRANSLATION_MAP.get(original_class_name, original_class_name)
        
        confidence_percentage = highest_conf_value * 100
        
        # Susun jawaban untuk dikirim ke HP Petani
        return {
            "status": "success",
            "filename": file.filename,
            "prediction": translated_class_name,
            "confidence": f"{confidence_percentage:.2f}%",
            "message": f"AI mendeteksi adanya {translated_class_name} dengan tingkat kepercayaan {confidence_percentage:.2f}%.",
            # BONUS: Kita kirimkan koordinat kotaknya untuk digambar oleh Flutter nanti!
            "detections": [
                {
                    "class": translated_class_name,
                    "confidence": float(highest_conf_box.conf[0]),
                    # Koordinat kotak: [x_min, y_min, x_max, y_max]
                    "box": highest_conf_box.xyxy[0].tolist() 
                }
            ]
        }
        
    except Exception as e:
        return JSONResponse(status_code=500, content={"error": str(e)})

@app.get("/")
def home():
    return {"message": "Central Melon YOLO Engine sedang berjalan."}