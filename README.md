# 📷 Camera App - Tugas 7

Aplikasi Flutter untuk mengakses kamera perangkat, mengambil foto, dan menampilkan preview hasil foto.

<img width="576" height="1280" alt="WhatsApp Image 2026-04-18 at 22 47 48" src="https://github.com/user-attachments/assets/c795531c-fb05-404b-ab3c-9e331059bfea" />
<img width="576" height="1280" alt="WhatsApp Image 2026-04-18 at 22 47 48--" src="https://github.com/user-attachments/assets/086c822d-7a54-478b-afd9-43589f2f108e" />

---
   
## 👤 Identitas Mahasiswa

| Field | Keterangan |
|-------|-----------|
| **Nama** | Muhammad Fajar Shodiq |
| **NIM** | 1202230045 |
| **Mata Kuliah** | Aplikasi Perangkat Bergerak |
| **Tugas** | Tugas 7 - Camera API |

---

## 📋 Deskripsi Aplikasi

Aplikasi **Camera App** adalah aplikasi mobile berbasis Flutter yang memanfaatkan **Camera API** untuk mengakses kamera perangkat Android. Aplikasi ini memungkinkan pengguna untuk:

- Membuka kamera depan maupun kamera belakang
- Mengambil foto dengan tampilan shutter button yang interaktif
- Mengatur mode flash (Off / Auto / Always On)
- Melihat preview hasil foto yang telah diambil
- Menyimpan foto secara otomatis ke penyimpanan lokal perangkat

---

## ✨ Fitur Utama

### 1. 🏠 Home Screen
- Tampilan awal dengan animasi skala pada ikon kamera
- Gradient background gelap yang elegan
- Tombol **"Buka Kamera"** dengan animasi press (scale animation)
- Pengecekan ketersediaan kamera sebelum membuka kamera

### 2. 📷 Camera Screen
- Preview kamera real-time dengan aspect ratio yang benar
- **Shutter button** dengan animasi scale saat ditekan
- Tombol **toggle flash** (Off → Auto → Always) dengan ikon yang berubah dan animasi rotasi
- Tombol **ganti kamera** (depan ↔ belakang)
- Flash efek putih saat foto diambil
- Loading indicator saat kamera sedang diinisialisasi
- Manajemen lifecycle kamera (pause/resume saat app background)

### 3. 🖼️ Preview Screen
- Menampilkan hasil foto menggunakan `Image.file`
- **InteractiveViewer** untuk zoom in/out pada foto
- Menampilkan nama file foto yang tersimpan
- Tombol **"Ambil Ulang"** untuk kembali ke kamera
- Tombol **"Tersimpan ✓"** dengan notifikasi snackbar path penyimpanan

---

## 🛠️ Teknologi & Package yang Digunakan

| Package | Versi | Fungsi |
|---------|-------|--------|
| `camera` | ^0.11.1 | Mengakses dan mengontrol kamera perangkat |
| `path_provider` | ^2.1.5 | Mendapatkan direktori penyimpanan lokal |
| `path` | ^1.9.1 | Manipulasi path file |
| `flutter` | SDK | Framework UI utama |

---

## 📁 Struktur Project

```
camera_app/
├── lib/
│   ├── main.dart           # Entry point & Home Screen
│   ├── camera_screen.dart  # Layar kamera utama
│   └── preview_screen.dart # Layar preview foto
├── android/                # Konfigurasi Android
├── pubspec.yaml            # Dependensi project
└── README.md               # Dokumentasi project
```

---

## ⚙️ Konfigurasi Android

Pada file `android/app/src/main/AndroidManifest.xml`, tambahkan permission berikut:

```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
```

---

## 🚀 Cara Menjalankan Aplikasi

### Prasyarat
- Flutter SDK (versi 3.x ke atas)
- Android Studio / VS Code
- Emulator Android atau perangkat fisik
- **Pastikan path Flutter SDK tidak mengandung spasi**

### Langkah-langkah

1. **Clone repository**
   ```bash
   git clone https://github.com/fajaaarrr/Tugas7-camera-API.git
   cd Tugas7-camera-API
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Jalankan aplikasi**
   ```bash
   flutter run
   ```

---

## 📱 Screenshot Alur Aplikasi

```
[Home Screen] ──► [Camera Screen] ──► [Preview Screen]
   Tap "Buka       Ambil foto dengan     Lihat hasil foto,
   Kamera"         shutter button        simpan atau ulang
```

---

## 🔧 Cara Kerja Teknis

### Inisialisasi Kamera
```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  cameras = await availableCameras(); // Mendapatkan daftar kamera
  runApp(const MyApp());
}
```

### Mengambil Foto & Menyimpan
```dart
final XFile imageFile = await _controller!.takePicture();
final Directory appDir = await getApplicationDocumentsDirectory();
final String filePath = path.join(appDir.path, 'CameraApp', 'Photos', 'IMG_$timestamp.jpg');
await File(imageFile.path).copy(filePath);
```

### Navigasi dengan Transisi Animasi
- **Home → Camera**: Menggunakan `FadeTransition`
- **Camera → Preview**: Menggunakan `SlideTransition` dari bawah ke atas

---

## 📝 Catatan

- Aplikasi ini dirancang untuk platform **Android**
- Foto akan tersimpan di direktori internal aplikasi: `Documents/CameraApp/Photos/`
- Nama file foto menggunakan timestamp dalam millisecond: `IMG_<timestamp>.jpg`

---

*Tugas 7 - Aplikasi Perangkat Bergerak | Telkom University*
