<p align="center">
  <img src="https://img.shields.io/badge/Platform-Android%20%7C%20iOS-green?style=for-the-badge" />
  <img src="https://img.shields.io/badge/Backend-FastAPI-009688?style=for-the-badge&logo=fastapi" />
  <img src="https://img.shields.io/badge/AI-YOLOv8%20%7C%20MobileNetV2-FF6F00?style=for-the-badge&logo=tensorflow" />
  <img src="https://img.shields.io/badge/Database-PostgreSQL-4169E1?style=for-the-badge&logo=postgresql" />
</p>

# 🍈 Central Melon

**AI-Driven SaaS Platform untuk Manajemen Greenhouse Melon Premium**

Central Melon adalah platform AgTech berbasis kecerdasan buatan (AI) yang dirancang untuk membantu petani melon premium dalam mendeteksi penyakit tanaman secara real-time melalui analisis citra daun. Platform ini menggabungkan **Computer Vision** (YOLOv8 & MobileNetV2) dengan aplikasi mobile modern untuk memberikan diagnosis instan dan rekomendasi penanganan langsung di lapangan.

---

## 📋 Daftar Isi

- [Ringkasan Sistem](#-ringkasan-sistem)
- [Fitur Utama](#-fitur-utama)
- [Tech Stack](#-tech-stack)
- [Arsitektur Sistem](#-arsitektur-sistem)
- [Struktur Proyek](#-struktur-proyek)
- [Alur Kerja Aplikasi](#-alur-kerja-aplikasi)
- [Penyakit yang Dideteksi](#-penyakit-yang-dideteksi)
- [Cara Menjalankan](#-cara-menjalankan)
- [API Reference](#-api-reference)
- [Environment Variables](#-environment-variables)
- [Tim & Kontributor](#-tim--kontributor)

---

## 🧠 Ringkasan Sistem

Central Melon terdiri dari **dua komponen utama** yang bekerja secara terintegrasi:

| Komponen | Teknologi | Peran |
|---|---|---|
| **Backend API** | Python / FastAPI | Menerima gambar daun, menjalankan inferensi AI, dan mengembalikan hasil prediksi penyakit beserta koordinat bounding box |
| **Mobile App** | Flutter / Dart | Menyediakan antarmuka kamera untuk memotret daun, mengirim gambar ke backend, dan menampilkan hasil diagnosis secara visual |

Kedua komponen dikelola dalam satu **Polyglot Monorepo** dengan orkestrasi via Docker Compose dan Makefile.

### Dual AI Engine

Backend menjalankan **dua model AI** secara paralel:

1. **YOLOv8 (`best.pt`)** — Object Detection model yang mampu mendeteksi lokasi penyakit pada daun dan mengembalikan bounding box coordinates. Digunakan pada endpoint utama `/api/v1/predict` melalui `main.py` root.
2. **MobileNetV2 (`central_melon_classifier.keras`)** — Image Classification model berbasis TensorFlow/Keras yang mengklasifikasikan keseluruhan gambar daun ke dalam 4 kategori penyakit. Digunakan melalui Clean Architecture pada `app/` module.

---

## ✨ Fitur Utama

### 📱 Mobile App (Flutter)

| Fitur | Deskripsi |
|---|---|
| **Onboarding** | Halaman perkenalan 3 slide dengan animasi PageView yang memperkenalkan fitur utama aplikasi |
| **Dashboard** | Halaman utama dengan tampilan data lingkungan greenhouse (suhu, kelembaban) dalam Glassmorphism card, serta riwayat scan terakhir |
| **AI Scanner** | Kamera real-time dengan overlay laser scanning animation. Satu tap untuk memotret dan langsung mengirim ke AI backend |
| **Analysis Result** | Menampilkan gambar hasil potret dengan bounding box overlay berwarna oranye di area penyakit, disertai nama penyakit, confidence score, dan treatment plan |
| **Encyclopedia** | Katalog referensi penyakit melon dengan deskripsi gejala dan rekomendasi fungisida/penanganan |

### 🖥️ Backend API (FastAPI)

| Fitur | Deskripsi |
|---|---|
| **Disease Prediction** | Endpoint `POST /api/v1/predict` menerima multipart image upload dan mengembalikan prediksi penyakit |
| **YOLOv8 Inference** | Deteksi objek dengan bounding box untuk lokalisasi area penyakit pada daun |
| **MobileNetV2 Classification** | Klasifikasi gambar ke 4 kategori penyakit dengan softmax probability |
| **Auto Translation** | Terjemahan otomatis nama penyakit dari bahasa Vietnam (dataset asli) ke Bahasa Indonesia |
| **Health Check** | Endpoint `GET /health` untuk monitoring status server |
| **CORS Middleware** | Cross-Origin Resource Sharing aktif untuk koneksi dari Flutter & web client |

### 🏗️ Infrastructure

| Fitur | Deskripsi |
|---|---|
| **PostgreSQL 15** | Database containerized via Docker, siap untuk fitur penyimpanan riwayat scan dan data pengguna |
| **pgAdmin 4** | Web-based database management tool, accessible di `localhost:5050` |
| **Makefile** | Shortcut commands untuk `up`, `down`, dan `run-backend` |
| **Clean Architecture** | Separation of concerns: models, schemas, crud, services, dan api |

---

## 🛠️ Tech Stack

### Backend
| Teknologi | Versi/Detail | Kegunaan |
|---|---|---|
| Python | 3.x | Runtime bahasa pemrograman |
| FastAPI | Latest | Web framework async untuk REST API |
| Uvicorn | Standard | ASGI server |
| Ultralytics | Latest | Library YOLOv8 untuk object detection |
| TensorFlow / Keras | Latest | Deep learning framework untuk MobileNetV2 |
| SQLAlchemy | ≥ 2.0 | Async ORM untuk PostgreSQL |
| Pydantic | ≥ 2.0 | Data validation & settings management |
| Alembic | ≥ 1.0 | Database migration tool |
| Pillow | Latest | Image processing |
| asyncpg | Latest | Async PostgreSQL driver |

### Mobile
| Teknologi | Versi | Kegunaan |
|---|---|---|
| Flutter | SDK ≥ 3.11.4 | Cross-platform mobile framework |
| Dart | Latest | Bahasa pemrograman |
| flutter_riverpod | ^3.3.1 | State management |
| go_router | ^17.2.2 | Declarative routing |
| camera | ^0.12.0 | Akses kamera native |
| http | ^1.2.0 | HTTP client untuk API calls |
| google_fonts | ^8.0.2 | Typography (Plus Jakarta Sans) |
| lucide_icons | ^0.257.0 | Icon pack modern |
| lottie | ^3.3.3 | Animasi Lottie |
| shimmer | ^3.0.0 | Loading skeleton effect |
| image_picker | ^1.0.7 | Pemilihan gambar dari galeri |
| path_provider | ^2.1.5 | Akses file system |
| shared_preferences | ^2.5.5 | Penyimpanan lokal |

### Infrastructure
| Teknologi | Kegunaan |
|---|---|
| Docker Compose | Orkestrasi container (PostgreSQL + pgAdmin) |
| PostgreSQL 15 | Relational database |
| pgAdmin 4 | Database administration GUI |
| Makefile | Task runner / build automation |

---

## 🏛️ Arsitektur Sistem

```
┌──────────────────────────────────────────────────────────────┐
│                      MOBILE APP (Flutter)                    │
│                                                              │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌─────────────┐  │
│  │Onboarding│  │Dashboard │  │ Scanner  │  │Encyclopedia │  │
│  └──────────┘  └──────────┘  └────┬─────┘  └─────────────┘  │
│                                   │                          │
│                          📸 Capture Image                    │
│                                   │                          │
│                        ┌──────────▼──────────┐               │
│                        │   HTTP Client        │               │
│                        │ (Multipart Upload)   │               │
│                        └──────────┬──────────┘               │
└───────────────────────────────────┼──────────────────────────┘
                                    │
                          POST /api/v1/predict
                          (image/jpeg, image/png)
                                    │
┌───────────────────────────────────▼──────────────────────────┐
│                    BACKEND API (FastAPI)                      │
│                                                              │
│  ┌─────────────┐    ┌──────────────────────┐                 │
│  │ API Router  │───▶│  Prediction Service  │                 │
│  │  (v1/)      │    │                      │                 │
│  └─────────────┘    │  ┌────────────────┐  │                 │
│                     │  │ YOLOv8 (best.pt)│  │                 │
│                     │  └────────────────┘  │                 │
│                     │  ┌────────────────┐  │                 │
│                     │  │ MobileNetV2    │  │                 │
│                     │  │ (.keras)       │  │                 │
│                     │  └────────────────┘  │                 │
│                     └──────────┬───────────┘                 │
│                                │                             │
│                     ┌──────────▼───────────┐                 │
│                     │   JSON Response      │                 │
│                     │  {prediction, conf,  │                 │
│                     │   bounding_box,      │                 │
│                     │   message}           │                 │
│                     └──────────────────────┘                 │
│                                                              │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐     │
│  │  Models  │  │ Schemas  │  │   CRUD   │  │    DB    │     │
│  │(SQLAlch.)│  │(Pydantic)│  │  (Ops)   │  │(Session) │     │
│  └──────────┘  └──────────┘  └──────────┘  └────┬─────┘     │
└─────────────────────────────────────────────────┼────────────┘
                                                  │
                                    ┌─────────────▼─────────┐
                                    │   PostgreSQL 15       │
                                    │   (Docker Container)  │
                                    └───────────────────────┘
```

---

## 📁 Struktur Proyek

```
central-melon/
│
├── 📄 .cursorrules                  # System prompt & coding standards
├── 📄 .env.example                  # Template environment variables
├── 📄 docker-compose.yml            # PostgreSQL + pgAdmin containers
├── 📄 Makefile                      # Task runner (up, down, run-backend)
├── 📄 README.md                     # Dokumentasi ini
│
├── 📂 apps/
│   │
│   ├── 📂 backend_api/              # ── BACKEND (Python/FastAPI) ──
│   │   ├── 📄 main.py               # Entry point YOLOv8 (standalone predict)
│   │   ├── 📄 requirements.txt      # Python dependencies
│   │   ├── 🧠 best.pt               # YOLOv8 trained weights (~6MB)
│   │   ├── 🧠 central_melon_classifier.keras  # MobileNetV2 weights (~9MB)
│   │   │
│   │   └── 📂 app/                  # Clean Architecture module
│   │       ├── 📄 __init__.py
│   │       ├── 📄 main.py           # FastAPI app factory + lifespan
│   │       │
│   │       ├── 📂 api/              # Presentation Layer
│   │       │   ├── 📄 dependencies.py
│   │       │   └── 📂 v1/
│   │       │       └── 📄 predict.py        # POST /api/v1/predict endpoint
│   │       │
│   │       ├── 📂 core/             # Configuration
│   │       │   └── 📄 config.py             # Pydantic Settings (DATABASE_URL)
│   │       │
│   │       ├── 📂 services/         # Business Logic Layer
│   │       │   └── 📄 prediction_service.py # AI inference logic (MobileNetV2)
│   │       │
│   │       ├── 📂 models/           # Data Layer (SQLAlchemy)
│   │       │   └── 🧠 central_melon_classifier.keras
│   │       │
│   │       ├── 📂 schemas/          # Pydantic schemas (DTO)
│   │       │
│   │       ├── 📂 crud/             # Database operations
│   │       │
│   │       └── 📂 db/               # Database session
│   │           └── 📄 session.py            # AsyncSession factory
│   │
│   └── 📂 mobile_app/              # ── MOBILE APP (Flutter/Dart) ──
│       ├── 📄 pubspec.yaml          # Flutter dependencies
│       ├── 📄 analysis_options.yaml # Lint rules
│       │
│       └── 📂 lib/                  # Source code
│           ├── 📄 main.dart         # App entry point (ProviderScope + MaterialApp)
│           │
│           ├── 📂 core/             # Shared infrastructure
│           │   ├── 📂 network/
│           │   │   ├── 📄 api_config.dart       # Base URL & endpoint config
│           │   │   └── 📄 http_client.dart      # Multipart upload client
│           │   ├── 📂 router/
│           │   │   └── 📄 app_router.dart       # GoRouter route definitions
│           │   ├── 📂 theme/
│           │   │   ├── 📄 app_theme.dart        # Material3 theme (Plus Jakarta Sans)
│           │   │   └── 📄 app_colors.dart       # Color palette (Forest Green)
│           │   └── 📂 utils/
│           │       └── 📄 bounding_box_calculator.dart  # YOLO bbox → screen coords
│           │
│           ├── 📂 features/         # Feature-First Architecture
│           │   ├── 📂 onboarding/
│           │   │   └── 📂 presentation/
│           │   │       └── 📄 onboarding_screen.dart    # 3-slide intro PageView
│           │   ├── 📂 dashboard/
│           │   │   └── 📂 presentation/
│           │   │       └── 📄 dashboard_screen.dart     # Home + environment cards
│           │   ├── 📂 scanner/
│           │   │   └── 📂 presentation/
│           │   │       ├── 📄 scanner_screen.dart        # Camera + laser overlay
│           │   │       └── 📄 analysis_result_screen.dart # Result + bbox overlay
│           │   └── 📂 encyclopedia/
│           │       └── 📂 presentation/
│           │           └── 📄 encyclopedia_screen.dart   # Disease reference catalog
│           │
│           └── 📂 shared/           # Reusable widgets
│               ├── 📄 glass_card.dart       # Glassmorphism card component
│               └── 📄 primary_button.dart   # Themed button with loading state
│
└── 📂 venv/                         # Python virtual environment (gitignored)
```

---

## 🔄 Alur Kerja Aplikasi

```mermaid
graph TD
    A[Petani membuka app] --> B[Onboarding Screen]
    B --> C[Dashboard]
    C --> D{Aksi}
    D --> E[Tap Scan Button]
    D --> F[Buka Encyclopedia]
    E --> G[Scanner Screen - Kamera aktif]
    G --> H[Petani memotret daun melon]
    H --> I[Gambar dikirim ke Backend via HTTP POST]
    I --> J[YOLOv8 / MobileNetV2 menganalisis gambar]
    J --> K{Penyakit terdeteksi?}
    K -- Ya --> L[Response: nama penyakit + confidence + bounding box]
    K -- Tidak --> M[Response: Daun Sehat]
    L --> N[Analysis Result Screen dengan bbox overlay]
    M --> N
    N --> O[Petani mendapat Treatment Plan]
    O --> C
    F --> P[Encyclopedia Screen - Daftar penyakit & penanganan]
    P --> C
```

### Detail Alur per Komponen

1. **Startup Backend**: Server FastAPI menyala → model AI (YOLOv8/MobileNetV2) dimuat ke RAM via `lifespan` event → siap menerima request.
2. **User Onboarding**: Pengguna baru disambut 3 halaman perkenalan → tap "Get Started" → masuk Dashboard.
3. **Dashboard**: Menampilkan data simulasi greenhouse (suhu 28°C, kelembaban 72%) dan riwayat scan terakhir.
4. **Scanning Flow**:
   - Tap tombol scan → kamera aktif dengan laser scanning animation.
   - Tap shutter → gambar dicapture via `camera` plugin.
   - `HttpClient` mengirim gambar sebagai `multipart/form-data` ke `POST /api/v1/predict`.
   - Backend memproses gambar: resize 224×224 → normalize → predict → return JSON.
5. **Result Display**: Gambar ditampilkan dengan bounding box overlay berwarna oranye. Di bawahnya muncul Glassmorphism card berisi diagnosis, confidence, dan saran penanganan.

---

## 🦠 Penyakit yang Dideteksi

| # | Nama Penyakit | Nama Lokal | Keterangan |
|---|---|---|---|
| 1 | **Downy Mildew** | Embun Bulu | Bercak kuning pada permukaan atas daun, pertumbuhan bulu halus di bawah |
| 2 | **Powdery Mildew** | Embun Tepung | Lapisan putih seperti tepung pada permukaan daun |
| 3 | **Gummy Stem Blight** | Busuk Batang | Lesi coklat bergetah pada batang dan daun |
| 4 | **Mosaic Virus** | Virus Mosaik | Pola belang-belang hijau terang dan gelap yang tidak teratur |
| 5 | **Healthy** | Daun Sehat | Tidak ada penyakit terdeteksi |

---

## 🚀 Cara Menjalankan

### Prasyarat

- [Python 3.10+](https://www.python.org/downloads/)
- [Flutter SDK ≥ 3.11.4](https://flutter.dev/docs/get-started/install)
- [Docker Desktop](https://www.docker.com/products/docker-desktop/) (untuk PostgreSQL)
- Perangkat Android / iOS fisik atau emulator

### 1. Clone Repository

```bash
git clone https://github.com/your-username/central-melon.git
cd central-melon
```

### 2. Jalankan Database (PostgreSQL + pgAdmin)

```bash
# Via Makefile
make up

# Atau langsung
docker compose up -d
```

- PostgreSQL: `localhost:5432` (user: `admin`, password: `admin`, db: `central_melon`)
- pgAdmin: `localhost:5050` (email: `admin@example.com`, password: `admin`)

### 3. Jalankan Backend API

```bash
cd apps/backend_api

# Buat virtual environment
python -m venv venv

# Aktivasi (Windows)
.\venv\Scripts\activate

# Install dependencies
pip install -r requirements.txt

# Jalankan server (YOLOv8 mode)
uvicorn main:app --host 0.0.0.0 --port 8000 --reload

# ATAU jalankan server (Clean Architecture / MobileNetV2 mode)
uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
```

Server berjalan di `http://localhost:8000`. Dokumentasi Swagger tersedia di `http://localhost:8000/docs`.

### 4. Jalankan Mobile App

```bash
cd apps/mobile_app

# Install dependencies
flutter pub get

# Jalankan di device/emulator
flutter run
```

> **⚠️ Penting**: Ubah `baseUrl` di `lib/core/network/api_config.dart` sesuai IP address laptop Anda jika menggunakan perangkat fisik.

---

## 📡 API Reference

### `GET /`

Health check sederhana.

**Response:**
```json
{
  "message": "Central Melon YOLO Engine sedang berjalan."
}
```

### `GET /health`

Status endpoint (Clean Architecture module).

**Response:**
```json
{
  "status": "Central Melon AI Engine is running"
}
```

### `POST /api/v1/predict`

Endpoint utama untuk prediksi penyakit daun melon.

**Request:**
- Content-Type: `multipart/form-data`
- Body: `file` (image/jpeg atau image/png)

**Response (penyakit terdeteksi):**
```json
{
  "status": "success",
  "filename": "leaf_photo.jpg",
  "prediction": "Downy Mildew (Embun Bulu)",
  "confidence": "87.50%",
  "message": "AI mendeteksi adanya Downy Mildew (Embun Bulu) dengan tingkat kepercayaan 87.50%.",
  "detections": [
    {
      "class": "Downy Mildew (Embun Bulu)",
      "confidence": 0.875,
      "box": [120.5, 85.3, 340.2, 290.1]
    }
  ]
}
```

**Response (daun sehat):**
```json
{
  "status": "success",
  "filename": "leaf_photo.jpg",
  "prediction": "Daun Sehat",
  "confidence": "N/A",
  "message": "AI tidak mendeteksi adanya penyakit pada daun ini.",
  "detections": []
}
```

---

## 🔐 Environment Variables

Salin `.env.example` menjadi `.env` dan sesuaikan:

```env
# Backend database connection
# Gunakan `localhost` jika backend berjalan di host (bukan Docker)
DATABASE_URL=postgresql+asyncpg://admin:admin@localhost:5432/central_melon
```

---

## 📐 Coding Standards

Proyek ini mengikuti prinsip-prinsip berikut:

- **Clean Architecture** — Separasi concerns: API handlers ≠ business logic ≠ data access
- **Feature-First Architecture** (Flutter) — Kode dikelompokkan berdasarkan fitur, bukan layer
- **SOLID Principles** — Single Responsibility, Open-Closed, Liskov Substitution, Interface Segregation, Dependency Inversion
- **DRY** — Don't Repeat Yourself
- **Async/Await** — Native async pada seluruh I/O operations

---

## 📄 Lisensi

Proyek ini dikembangkan untuk keperluan kompetisi hackathon dan riset pertanian presisi.

---

<p align="center">
  <b>🍈 Central Melon — Empowering Smart Melon Farming with AI 🍈</b>
  <br />
  <sub>Built with ❤️ using FastAPI, Flutter, YOLOv8, and MobileNetV2</sub>
</p>
