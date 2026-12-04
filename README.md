
# Flutter Firebase Project

<p align="center">
  <img src="https://readme-typing-svg.demolab.com?font=Fira+Code&weight=700&size=20&duration=2500&pause=1000&color=00BFFF&center=true&vCenter=true&width=650&height=45&lines=01.+NOTIFIKASI" alt="Notifikasi" />
</p>

<table align="center">
  <tr>
    <td align="center" width="50%">
      <img src="notification_api/ss/Notif.png" width="100%" alt="Notifikasi" />
      <br />
      <b>Notifikasi</b>
      <br />
      <sub>Tampilan notifikasi yang diterima oleh pengguna melalui aplikasi.</sub>
    </td>
    <td align="center" width="50%">
      <img src="notification_api/ss/Notif%20Semua.png" width="100%" alt="Notifikasi Semua" />
      <br />
      <b>Notifikasi Semua</b>
      <br />
      <sub>Menampilkan kumpulan notifikasi yang tersedia pada perangkat.</sub>
    </td>
  </tr>
</table>

---

<p align="center">
  <img src="https://readme-typing-svg.demolab.com?font=Fira+Code&weight=700&size=20&duration=2500&pause=1000&color=00BFFF&center=true&vCenter=true&width=650&height=45&lines=02.+NOTIFIKASI+LONG+TEXT" alt="Notifikasi Long Text" />
</p>

<table align="center">
  <tr>
    <td align="center" width="50%">
      <img src="notification_api/ss/Longtext.png" width="100%" alt="Long Text" />
      <br />
      <b>Long Text Notification</b>
      <br />
      <sub>Menampilkan notifikasi dengan konten teks yang lebih panjang.</sub>
    </td>
    <td align="center" width="50%">
      <img src="notification_api/ss/Detail_LongText.jpeg" width="100%" alt="Detail Long Text" />
      <br />
      <b>Detail Long Text</b>
      <br />
      <sub>Menampilkan detail notifikasi dengan isi pesan panjang.</sub>
    </td>
  </tr>
</table>

---

<p align="center">
  <img src="https://readme-typing-svg.demolab.com?font=Fira+Code&weight=700&size=20&duration=2500&pause=1000&color=00BFFF&center=true&vCenter=true&width=650&height=45&lines=03.+POPUP+NOTIFICATION" alt="Popup Notification" />
</p>

<table align="center">
  <tr>
    <td align="center" width="50%">
      <img src="notification_api/ss/Popup%20Notif.jpeg" width="100%" alt="Popup Notification" />
      <br />
      <b>Popup Notification</b>
      <br />
      <sub>Menampilkan notifikasi dalam bentuk popup pada aplikasi.</sub>
    </td>
    <td align="center" width="50%">
      <img src="notification_api/ss/Popup%20Notif%20Long%20Text.jpeg" width="100%" alt="Popup Long Text" />
      <br />
      <b>Popup Long Text</b>
      <br />
      <sub>Menampilkan popup notifikasi dengan konten pesan yang panjang.</sub>
    </td>
  </tr>
</table>

---

<p align="center">
  <img src="https://readme-typing-svg.demolab.com?font=Fira+Code&weight=700&size=20&duration=2500&pause=1000&color=00BFFF&center=true&vCenter=true&width=650&height=45&lines=04.+DETAIL+NOTIFICATION" alt="Detail Notification" />
</p>

<table align="center">
  <tr>
    <td align="center" width="50%">
      <img src="notification_api/ss/Detail%20Notif.jpeg" width="100%" alt="Detail Notification" />
      <br />
      <b>Detail Notification</b>
      <br />
      <sub>Menampilkan informasi detail dari notifikasi yang diterima.</sub>
    </td>
    <td align="center" width="50%">
      <img src="notification_api/ss/View%20Popup.jpeg" width="100%" alt="View Popup" />
      <br />
      <b>View Popup</b>
      <br />
      <sub>Menampilkan tampilan popup notifikasi pada aplikasi.</sub>
    </td>
  </tr>
</table>


## Getting Started

Ikuti langkah-langkah berikut untuk mengunduh, menginstal, dan menjalankan project Flutter Firebase ini di komputer lokal.

### 1. Prerequisites

Pastikan perangkat sudah memiliki beberapa tools berikut:

| Tools | Keterangan |
|---|---|
| [Git](https://git-scm.com/downloads) | Untuk clone repository |
| [Flutter SDK](https://docs.flutter.dev/get-started/install) | Framework aplikasi |
| [Dart SDK](https://dart.dev/get-dart) | Bahasa pemrograman Flutter |
| [Android Studio](https://developer.android.com/studio) | IDE dan Android Emulator |
| [Visual Studio Code](https://code.visualstudio.com/) | Code Editor |
| [Firebase Console](https://console.firebase.google.com/) | Konfigurasi Firebase |

### 2. Clone Repository

Buka terminal atau PowerShell, kemudian jalankan perintah berikut:

```bash
git clone --branch Tugas-Pertemuan-10 --single-branch https://github.com/NuxMann/Latihan_Firebase_1124160069.git
```

Masuk ke direktori repository:

```bash
cd Latihan_Firebase_1124160069
```

### 3. Install Flutter Dependencies

Masuk ke direktori aplikasi Flutter yang memiliki file `pubspec.yaml`.

```bash
cd Aplikasi
```

Unduh seluruh dependency Flutter:

```bash
flutter pub get
```

Periksa konfigurasi Flutter:

```bash
flutter doctor
```

### 4. Firebase Configuration

Project ini menggunakan Firebase sebagai layanan backend.

Untuk menjalankan aplikasi dengan Firebase:

1. Buka [Firebase Console](https://console.firebase.google.com/).
2. Pilih atau buat Firebase Project.
3. Tambahkan aplikasi Android ke Firebase Project.
4. Sesuaikan konfigurasi Firebase dengan package name aplikasi.
5. Tempatkan file `google-services.json` pada:

```text
android/app/google-services.json
```

6. Pastikan Firebase Authentication dan Firebase Cloud Messaging sudah dikonfigurasi sesuai fitur yang digunakan.

> Catatan: Gunakan konfigurasi Firebase milik sendiri. Jangan mengunggah file kredensial atau secret pribadi ke repository publik.

### 5. Run Flutter Application

Pastikan Android Emulator atau perangkat Android sudah terhubung.

Periksa perangkat:

```bash
flutter devices
```

Jalankan aplikasi:

```bash
flutter run
```


### 6. Notification API (Python)

Project ini menyediakan Notification API berbasis **Python** yang digunakan untuk menangani layanan pengiriman notifikasi ke aplikasi Flutter.

#### Prerequisites

Pastikan Python dan pip sudah terinstal.

- [Python 3](https://www.python.org/downloads/)
- pip (Python Package Manager)

Periksa instalasi:

```bash
python --version
pip --version
```

#### Navigate to API Directory

Masuk ke direktori Notification API:

```bash
cd notification_api
```

#### Create Virtual Environment

Buat virtual environment untuk mengisolasi dependency Python:

```bash
python -m venv .venv
```

Aktifkan virtual environment.

**Windows PowerShell:**

```powershell
.\.venv\Scripts\Activate.ps1
```

**Windows CMD:**

```cmd
.venv\Scripts\activate.bat
```

**Linux / macOS:**

```bash
source .venv/bin/activate
```

#### Install Dependencies

Jika project menyediakan `requirements.txt`, instal seluruh dependency:

```bash
pip install -r requirements.txt
```

#### Run Notification API

Jalankan file utama Python sesuai entry point yang tersedia pada project.

Contoh jika file utamanya `app.py`:

```bash
python app.py
```

#### API Configuration

| Configuration | Value |
|---|---|
| Backend Language | Python |
| Host | `0.0.0.0` |
| Port | `5000` |
| Emulator API URL | `http://10.0.2.2:5000/api` |

#### API Access

- **Android Emulator:** `http://10.0.2.2:5000/api`
- **Local Computer:** `http://127.0.0.1:5000/api`
- **Physical Android Device:** `http://IP-KOMPUTER:5000/api`

> **Important:** Pastikan server Python berjalan sebelum aplikasi Flutter menggunakan Notification API. Untuk perangkat Android fisik, komputer dan HP harus berada pada jaringan lokal yang sama.

#### Stop API Server

Untuk menghentikan server, tekan:

```bash
CTRL + C
```

Untuk keluar dari virtual environment:

```bash
deactivate
```

---

## Project Structure

```text
Latihan_Firebase_1124160069/
│
├── Aplikasi/
│   └── Flutter Application
│
├── Tugas 2.0 Mencoba API Publik/
│
└── notification_api/
    └── routes/
        └── API Routes
```

---



---
