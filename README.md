# 🎱 Billiardz

Billiardz merupakan aplikasi pemesanan meja billiard berbasis mobile yang dikembangkan menggunakan framework **Flutter**. Aplikasi ini dirancang untuk memudahkan pengguna dalam melihat informasi meja billiard, memilih meja yang tersedia, melakukan pemesanan, serta mengakses informasi pembayaran melalui smartphone.

Billiardz hadir sebagai solusi digital untuk mempermudah proses reservasi meja billiard agar lebih praktis, cepat, dan terorganisir.

---

## 📌 Fitur

- [x] Menampilkan daftar meja billiard.
- [x] Menampilkan foto meja billiard.
- [x] Melihat informasi dan status ketersediaan meja.
- [x] Melakukan pemesanan meja billiard.
- [x] Menampilkan halaman pembayaran.
- [x] Menampilkan notifikasi aplikasi.
- [ ] Riwayat pemesanan.


---

## 📱 Tampilan Aplikasi (Screenshot)

Berikut merupakan beberapa tampilan antarmuka aplikasi Billiardz.

> Letakkan screenshot aplikasi pada folder `screenshots` di dalam repository GitHub.

| Halaman Utama | Daftar Meja |
|:---:|:---:|
| ![Home](screenshots/home.png) | ![Daftar Meja](screenshots/daftar_meja.png) |

| Detail Meja | Pembayaran |
|:---:|:---:|
| ![Detail Meja](screenshots/detail_meja.png) | ![Pembayaran](screenshots/pembayaran.png) |

| Notifikasi |
|:---:|
| ![Notifikasi](screenshots/notifikasi.png) |

---

## 🛠️ Teknologi yang Digunakan

Berikut merupakan teknologi dan tools yang digunakan dalam pengembangan aplikasi Billiardz:

- **Flutter** – Framework pengembangan aplikasi mobile.
- **Dart** – Bahasa pemrograman utama.
- **Dio** – Library untuk komunikasi dan pengambilan data melalui API.
- **Android Studio** – IDE untuk pengembangan aplikasi Android.
- **Visual Studio Code** – Code editor.
- **Git & GitHub** – Version control dan penyimpanan source code.

---

## 💻 Persyaratan Sistem

Sebelum menjalankan project Billiardz, pastikan perangkat sudah memiliki:

- Flutter SDK.
- Dart SDK.
- Android Studio atau Visual Studio Code.
- Android Emulator atau smartphone Android.
- Koneksi internet untuk mengakses API.

---

## 🚀 Cara Menjalankan Project

Ikuti langkah-langkah berikut untuk menjalankan aplikasi Billiardz di komputer:

**1. Clone Repository**

Buka CMD atau terminal, kemudian jalankan perintah:

```bash
git clone URL_REPOSITORY_GITHUB
```

**2. Masuk ke Folder Project**

```bash
cd Billiardz
```

**3. Install Dependencies**

```bash
flutter pub get
```

**4. Periksa Konfigurasi Flutter**

```bash
flutter doctor
```

**5. Jalankan Aplikasi**

```bash
flutter run
```

Pastikan emulator atau perangkat Android sudah terhubung sebelum menjalankan aplikasi.

---

## 📂 Struktur Project

Struktur folder utama aplikasi Billiardz:

```text
Billiardz/
│
├── android/
├── assets/
├── lib/
│   └── features/
│       └── billiard_booking/
│           ├── home_page.dart
│           ├── meja_foto.dart
│           ├── payment_page.dart
│           └── notification_page.dart
│
├── test/
├── pubspec.yaml
├── pubspec.lock
└── README.md
```

*Struktur di atas merupakan gambaran awal dan dapat disesuaikan dengan struktur folder project sebenarnya.*

---

## 👨‍💻 Developer

Project **Billiardz** dikembangkan sebagai bagian dari kegiatan pembelajaran mata kuliah Mobile Programming.

Pengembangan aplikasi ini bertujuan untuk menerapkan pemrograman mobile menggunakan Flutter serta mengintegrasikan aplikasi dengan layanan API.

---

## 📅 Pengembangan Selanjutnya

Aplikasi Billiardz masih dalam tahap pengembangan. Beberapa fitur akan terus disempurnakan untuk meningkatkan kenyamanan dan kemudahan pengguna dalam melakukan pemesanan meja billiard.

Terima kasih telah mengunjungi repository Billiardz! 🎱
