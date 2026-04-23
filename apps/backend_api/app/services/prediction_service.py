import tensorflow as tf
import numpy as np
from PIL import Image
import io
import os

# Daftar kelas harus SAMA PERSIS dengan urutan folder saat training
CLASS_NAMES = ['downy_mildew', 'gummy_stem_blight', 'healthy', 'powdery_mildew']

# Variabel global untuk menyimpan model di memori
_model = None


def load_model():
    """Memuat model .keras ke memori (dipanggil sekali saat startup)."""
    global _model
    model_path = os.path.join(
        os.path.dirname(__file__), '..', 'models', 'central_melon_classifier.keras'
    )
    model_path = os.path.normpath(model_path)

    print(f"[MODEL] Memuat model dari: {model_path}")
    try:
        _model = tf.keras.models.load_model(model_path)
        print("[OK] Model berhasil dimuat ke memori!")
    except Exception as e:
        print(f"[ERROR] Gagal memuat model: {e}")
        raise


def prepare_image(image_bytes: bytes) -> np.ndarray:
    """Memproses gambar mentah menjadi format yang siap dibaca MobileNetV2."""
    # Buka gambar menggunakan Pillow
    img = Image.open(io.BytesIO(image_bytes))

    # Konversi ke RGB (mencegah error jika gambar berformat PNG transparan)
    if img.mode != "RGB":
        img = img.convert("RGB")

    # Ubah ukuran menjadi 224x224 (Standar input MobileNetV2)
    img = img.resize((224, 224))

    # Ubah gambar menjadi matriks angka (numpy array)
    img_array = tf.keras.preprocessing.image.img_to_array(img)

    # AI meminta format (Batch, Tinggi, Lebar, Warna), tambah dimensi ke-0
    img_array = np.expand_dims(img_array, axis=0)

    return img_array


def predict(image_bytes: bytes) -> dict:
    """Menjalankan inferensi AI terhadap gambar dan mengembalikan hasil prediksi."""
    if _model is None:
        raise RuntimeError("Model belum dimuat! Pastikan load_model() sudah dipanggil.")

    # Proses gambar agar siap dibaca AI
    processed_image = prepare_image(image_bytes)

    # Eksekusi tebakan AI
    predictions = _model.predict(processed_image)

    # Ambil probabilitas tertinggi menggunakan softmax
    score = tf.nn.softmax(predictions[0])
    predicted_class = CLASS_NAMES[np.argmax(score)]
    confidence = float(100 * np.max(score))

    return {
        "prediction": predicted_class,
        "confidence": f"{confidence:.2f}%",
        "message": f"AI yakin {confidence:.2f}% bahwa daun ini mengalami {predicted_class.replace('_', ' ').title()}.",
    }
