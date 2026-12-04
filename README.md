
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

### 6. Notification API Configuration

Project ini juga memiliki folder `notification_api` untuk layanan API notifikasi.

Konfigurasi server yang digunakan:

| Configuration | Value |
|---|---|
| Host | `0.0.0.0` |
| Port | `5000` |
| Emulator API URL | `http://10.0.2.2:5000/api` |

Untuk menjalankan Notification API:

1. Buka terminal baru.
2. Masuk ke folder API:

```bash
cd notification_api
```

3. Periksa file dokumentasi dan dependency API.
4. Instal dependency sesuai konfigurasi project.
5. Jalankan server menggunakan perintah yang disediakan oleh project API.

> Catatan: `10.0.2.2` digunakan sebagai alamat host komputer dari Android Emulator. Jika menggunakan perangkat Android fisik, sesuaikan alamat API dengan IP lokal komputer yang menjalankan server.

### 7. Troubleshooting

Jika mengalami kendala ketika menjalankan aplikasi, coba beberapa perintah berikut:

**Membersihkan cache build Flutter:**

```bash
flutter clean
flutter pub get
```

**Memeriksa konfigurasi Flutter:**

```bash
flutter doctor -v
```

**Memeriksa perangkat Android:**

```bash
flutter devices
```

**Menjalankan ulang aplikasi:**

```bash
flutter run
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
