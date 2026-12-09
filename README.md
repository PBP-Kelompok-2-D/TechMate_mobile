[![CI](https://github.com/PBP-Kelompok-2-D/TechMate_mobile/actions/workflows/main.yaml/badge.svg)](https://github.com/PBP-Kelompok-2-D/TechMate_mobile/actions/workflows/main.yaml)

# 📱💻 TechMate_Mobile

Sebuah Aplikasi berbasis komunitas untuk mendukung gaya hidup berkelanjutan (*Sustainable Living*) melalui pencegahan limbah elektronik (*E-Waste Prevention*). Platform ini membantu mahasiswa dan masyarakat cerdas dalam memilih, merawat, dan memperpanjang masa pakai gadget (HP, Laptop, Tablet) melalui filter kebutuhan tepat sasaran, direktori perbaikan mandiri, forum komunitas, dan jual-beli gadget seken.

> [Figma](https://www.figma.com/design/caLUNONMKw3LSA9SsnYega/TechMate?node-id=0-1&t=SADg5riyhZINLyCG-1)
---


## Setup


- URL Website: [https://vebian-francois-techmate.pws.cs.ui.ac.id](https://vebian-francois-techmate.pws.cs.ui.ac.id/)
- Endpoint: https://vebian-francois-techmate.pws.cs.ui.ac.id/api/v1/
- Repo Backend: https://github.com/PBP-Kelompok-2-D/TechMate.git *(sesuaikan dengan URL repositori backend kelompok)*

Clone repo dan install dependensi yang dibutuhkan
```bash
git clone https://github.com/PBP-Kelompok-2-D/TechMate_mobile.git
```

Masuk kedalam direktori (root folder) yang baru saja diclone dan jalankan

```bash
flutter pub get
```

Siapkan file *.g.dart

```bash
dart run build_runner build --delete-conflicting-outputs
```

Untuk menjalankan aplikasi (beberapa cara)

* browser chromium

```bash
flutter run -d chrome --web-port=8080 --dart-define=API_BASE_URL=https://vebian-francois-techmate.pws.cs.ui.ac.id
```

* Android lewat kabel (debugging)

```bash
flutter run --dart-define=API_BASE_URL=https://vebian-francois-techmate.pws.cs.ui.ac.id
```

* atau jika ingin menjalankan secara lokal dengan membuat database sendiri dari repo backend sebelumnya

```bash
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000
```

> Pastikan anda memiliki flutter, dart dan tempat untuk menjalankannya (browser chromium, android Studio, dll)



## 1. Latar Belakang & Deskripsi Masalah 🔍

Limbah elektronik (*e-waste*) merupakan salah satu kategori limbah dengan pertumbuhan paling pesat di dunia. Di kalangan mahasiswa dan masyarakat umum, pergantian perangkat elektronik sering kali terjadi secara prematur akibat:
1. **Ketidaksesuaian Pembelian**: Pengguna membeli perangkat yang spesifikasinya kurang atau terlalu berlebihan karena bingung membaca istilah teknis.
2. **Ketiadaan Panduan Kerusakan Ringan**: Masalah sepele (seperti baterai bocor atau sistem lambat) langsung memicu keputusan membuang/mengganti perangkat baru ketimbang melakukan servis atau peningkatan komponen (*upgrade*).
3. **Minimnya Sirkulasi Gadget Bekas Terpercaya**: Sulitnya menemukan wadah jual-beli perangkat *second-hand* lokal yang berorientasi pada transparansi kondisi barang.

Proyek ini hadir di dengan tema **Sustainable Living (Sub-tema: Waste Management & Conscious Shopping)** untuk mempromosikan prinsip ekonomi sirkular pada produk elektronik konsumen: *Choose Right, Fix First, Pass It On*.

---

## 2. Peran Pengguna (*User Roles*) 👥

Aplikasi membagi hak akses ke dalam 2 kategori:

1. **Pengguna Belum Login (*Guest / Public*)**:
   - Menjelajah katalog spesifikasi perangkat (HP, Laptop, Tablet).
   - Menggunakan fitur filter kebutuhan (berdasarkan harga, kebutuhan aplikasi, dan batas spesifikasi).
   - Membaca artikel diagnosis pada modul *Troubleshooting*.
   - Melihat forum diskusi tanya-jawab dan ulasan komunitas.
   - Melihat daftar listing gadget bekas di marketplace.

2. **Pengguna Terotentikasi (*Authenticated User*)**:
   - Memberikan rating dan ulasan perangkat (*Review*).
   - Membuat *thread* pertanyaan baru atau menjawab pertanyaan di forum komunitas.
   - Mengunggah postingan penjualan gadget bekas di marketplace (termasuk foto kondisi fisik dan titik lokasi COD).
   - Menyimpan perangkat incaran ke daftar favorit (*Watchlist*).

---

## 3. Integrasi REST API Dari PWS 🌐

Aplikasi **TechMate_Mobile** terhubung dengan REST API backend Django pada PWS (`https://vebian-francois-techmate.pws.cs.ui.ac.id`) menggunakan format **JSON** dan autentikasi token (`Authorization: Token <token>`).

### - Daftar *endpoint* untuk modul **Vebian** (Authentication, Profile dan Report)

| Endpoint | HTTP Method | Kegunaan |
| :--- | :---: | :--- |
| `/api/v1/auth/token/` | `POST` | Login pengguna untuk mendapatkan `token` autentikasi dan `profile_id`. |
| `/api/v1/auth/logout/` | `POST` | Logout pengguna dengan menghapus `token` aktif dari server. |
| `/api/v1/profile/` | `GET` | Mengambil daftar profil pengguna (mendukung filter) |
| `/api/v1/profile/<uuid:profile_id>/` | `GET` | Mengambil detail profil pengguna berdasarkan `profile_id` |
| `/api/v1/profile/<uuid:profile_id>/` | `PUT`, `PATCH` | Memperbarui data profil milik user yang sedang login. |
| `/api/v1/profile/<uuid:profile_id>/report/` | `POST` | Mengirim laporan pelanggaran terhadap pengguna lain |
| `/api/v1/reports/` | `GET` | Mengambil daftar laporan pengguna (khusus admin/*superuser*). |

---

##  4. Daftar Modul Rencana & Pembagian Tugas 📝



| No | Nama Modul | Tanggung Jawab & Deskripsi Fitur | Anggota Penanggung Jawab |
| :---: | :--- | :--- | :--- |
| **1** | **Authentication & User Profile Management** | - Registrasi, login, logout, dan manajemen sesi berbasis otentikasi.<br>- Halaman profil pengguna (menampilkan riwayat listing barang bekas, reputasi komunitas, dan perangkat tersimpan).<br>- Pengaturan hak akses (middleware/guard) antara Guest dan Registered User. | **Vebian** |
| **2** | **Device Explorer** | - Konsumsi API spesifikasi HP/Laptop/Tablet.<br>- Filter pencarian multi-parameter: rentang harga, spesifikasi minimal (RAM, CPU, Storage), dan preset kebutuhan komputasi (misal: *Coding/VM*, *Desain*, *Harian*).<br>- Halaman detail perbandingan spesifikasi gadget. | **Ahmad** |
| **3** | **Community Forum & Reviews** | - Sistem rating dan ulasan perangkat dengan fokus durabilitas (apakah awet dipakai >2 tahun).<br>- Forum diskusi tanya-jawab (Q&A) seputar rekomendasi dan troubleshooting gadget.<br>- Fitur upvote/like dan komentar balasan pada thread forum. | **Rasya** |
| **4** | **Troubleshooting** | - Modul pencarian dan penanganan gejala kerusakan umum (baterai cepat habis, overheating, layar bergaris).<br>- Edukasi kelayakan servis mandiri vs tukar tambah.<br>- Tautan cerdas yang menghubungkan artikel gejala kerusakan ke topik thread forum terkait. | **Naufal** |
| **5** | **Marketplace** | - Form pembuatan listing jual gadget bekas (kondisi baterai/fisik, kelengkapan, harga, area COD).<br>- Katalog penjelajahan bursa barang bekas dengan filter lokasi terdekat.<br>- Tombol integrasi kontak langsung ke penjual (*Direct WhatsApp link*). | **Raya** |

---

## Anggota

- **Ahmad Shanahan Zorya** - 2506541894
- **Muhammad Ghaisan Raya** - 2506624493
- **Muhammad Naufal Rizki Fadhlurrahman** - 2506623490
- **Rasya Al Hawari** - 2506534176
- **Vebian Francois Ariftya Manurung** - 2506543363

## AI
- **Vebian Francois Ariftya Manurung**
   - Saya menggunakan AI model GEMINI pada pengerjaan tugas ini dan modul saya, terlebih dalam hal update dan memasukkan input id/username untuk mencari profile pengguna diri maupun orang lain. Lalu saya juga memakai bantuan AI untuk merged modul teman saya yang lain.
   
## Bonus (Video)

https://drive.google.com/file/d/1QicCcgRdEoSgYGP19qG37Yh4TXXqQJyN/view?usp=drivesdk
