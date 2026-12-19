# PipoSmart Laundry Management System

PipoSmart adalah aplikasi manajemen operasional laundry berbasis Flutter, Golang, dan MySQL. Repository ini memisahkan frontend Flutter dan backend REST API Golang.

> **Status dokumentasi:** disusun berdasarkan struktur repository dan potongan kode yang diperiksa pada 19 Desember 2026. Bagian yang belum dapat diverifikasi ditandai secara eksplisit.

## Teknologi

### Frontend
- Flutter
- Dart SDK `^3.14.3`
- `material_ui`
- `http`
- `flutter_secure_storage`

### Backend
- Go `1.27.3` (sesuai `backend/go.mod`)
- Gin
- GORM
- MySQL Driver
- JWT (`github.com/golang-jwt/jwt/v5`)
- bcrypt (`golang.org/x/crypto/bcrypt`)
- CORS (`github.com/gin-contrib/cors`)
- godotenv

### Database dan version control
- MySQL 8.0+
- Git

## Fitur aplikasi

Berdasarkan modul dan route backend yang tersedia:
- Login menggunakan email dan password.
- Verifikasi identitas pengguna melalui endpoint `/auth/me`.
- Dashboard summary.
- Manajemen pelanggan: daftar, detail, tambah, ubah, dan ubah status aktif.
- Manajemen layanan: daftar, detail, tambah, ubah, dan ubah status aktif.
- Manajemen pesanan/transaksi: daftar, detail, tambah, dan perubahan status.
- Pencatatan pembayaran dan riwayat pembayaran.
- Pembayaran mendukung metode `cash`, `transfer`, dan `qris`.
- Item layanan menggunakan satuan `kg` atau `pcs`.
- Pencatatan pembayaran mendukung pembayaran sebagian/DP dan pelunasan melalui beberapa pembayaran, selama tidak melebihi sisa tagihan.

Catatan: endpoint penghapusan permanen tidak ditemukan pada route yang diperiksa. Status pelanggan dan layanan diubah melalui endpoint `PATCH .../status`.

## Struktur repository

```text
Pipo/
├── backend/
│   ├── cmd/
│   │   ├── api/              # Entry point API
│   │   └── seed/             # Seeder akun administrator
│   ├── internal/
│   │   ├── config/
│   │   ├── database/
│   │   ├── middleware/
│   │   ├── modules/
│   │   │   ├── auth/
│   │   │   ├── customer/
│   │   │   ├── dashboard/
│   │   │   ├── service/
│   │   │   ├── transaction/
│   │   │   └── user/
│   │   └── routes/
│   ├── .env.example
│   ├── go.mod
│   └── go.sum
├── database/
│   └── schema.sql
├── docs/
│   ├── api-documentation.md
│   ├── erd.md
│   └── testing-report.md
├── frontend/
│   ├── lib/
│   ├── android/
│   ├── web/
│   └── pubspec.yaml
├── screenshots/
└── README.md
```

## Persyaratan

- Flutter SDK yang kompatibel dengan Dart `^3.14.3`.
- Go `1.27.3` atau versi yang kompatibel dengan deklarasi module.
- MySQL 8.0+.
- Git.

## Persiapan database

1. Buat atau siapkan server MySQL.
2. Jalankan file `database/schema.sql` pada server MySQL.
3. Pastikan database `pipo_db` tersedia.
4. Periksa konfigurasi koneksi database pada environment backend.

**Peringatan:** `database/schema.sql` berisi `DROP TABLE IF EXISTS` untuk tabel aplikasi sebelum membuat ulang tabel. Menjalankan file ini pada database berisi data dapat menghapus data yang ada. Backup database terlebih dahulu.

## Konfigurasi backend

Buat file `backend/.env` secara lokal. Jangan commit file ini ke Git.

Variabel konfigurasi yang dibaca backend:

```dotenv
APP_NAME=PipoSmart
APP_ENV=development
APP_PORT=8081

DB_HOST=127.0.0.1
DB_PORT=3306
DB_USER=root
DB_PASSWORD=
DB_NAME=pipo_db

JWT_SECRET=GANTI_DENGAN_SECRET_RANDOM_YANG_KUAT
JWT_EXPIRE_HOURS=24

ADMIN_NAME=Administrator
ADMIN_EMAIL=admin@example.com
ADMIN_PASSWORD=GANTI_DENGAN_PASSWORD_MINIMAL_12_KARAKTER
```

Nilai di atas adalah contoh konfigurasi, bukan kredensial produksi. Sesuaikan host, port, username, dan password MySQL dengan lingkungan lokal. `JWT_SECRET` wajib diisi. Seeder membutuhkan `ADMIN_NAME`, `ADMIN_EMAIL`, dan `ADMIN_PASSWORD`; password administrator minimal 12 karakter.

## Menjalankan backend

Dari direktori root repository:

```bash
cd backend
go mod download
go run ./cmd/api
```

Backend menggunakan `APP_PORT` sebagai port listener. Periksa log startup untuk memastikan koneksi database berhasil dan server mulai berjalan.

Health check:

```http
GET http://localhost:8081/api/v1/health
```

Sesuaikan port dengan `APP_PORT` yang digunakan.

## Membuat akun administrator awal

Pastikan environment backend sudah memuat:
- `ADMIN_NAME`
- `ADMIN_EMAIL`
- `ADMIN_PASSWORD`

Kemudian dari direktori `backend`:

```bash
go run ./cmd/seed
```

Seeder membuat role `admin` bila belum ada, membuat akun administrator bila email belum terdaftar, dan menyimpan password dalam bentuk hash bcrypt. Jika akun dengan email tersebut sudah ada, seeder tidak mengubah akun yang ada.

## Menjalankan frontend

Dari direktori root repository:

```bash
cd frontend
flutter pub get
flutter run
```

Untuk menjalankan Flutter Web menggunakan web-server pada port 8080 (sesuai konfigurasi CORS lokal yang terlihat pada backend):

```bash
flutter run -d web-server --web-hostname 0.0.0.0 --web-port 8080
```

Pastikan base URL API pada konfigurasi frontend mengarah ke alamat backend yang benar untuk perangkat/target yang digunakan.

## API

Base path API adalah `/api/v1`. Endpoint dan contoh request dirangkum pada [docs/api-documentation.md](docs/api-documentation.md).

## Database

- SQL schema: [database/schema.sql](database/schema.sql)
- ERD: [docs/erd.md](docs/erd.md)

Repository yang diperiksa menggunakan SQL schema. Tidak ditemukan pemanggilan `AutoMigrate`, `CreateTable`, atau mekanisme migration terpisah pada pencarian kode Go yang dilakukan. Karena itu, `schema.sql` didokumentasikan sebagai skrip pembuatan struktur database, bukan sebagai migration versioned.

## Testing dan quality assurance

Rekap bukti yang tersedia terdapat pada [docs/testing-report.md](docs/testing-report.md). Hasil Flutter Analyzer terakhir yang dilaporkan:

```text
No issues found! (ran in 17.6s)
```

Pengujian fungsional sebelumnya dinyatakan telah dilakukan oleh pengembang. Detail kasus dan hasil per kasus perlu diisi dari catatan/screenshot pengujian asli apabila akan disajikan sebagai test case formal.

## Screenshots

Simpan screenshot aplikasi yang relevan di folder `screenshots/`, misalnya:
- `login.png`
- `dashboard.png`
- `customers.png`
- `services.png`
- `transactions.png`
- `status.png`
- `account.png`

Tambahkan gambar ke repository sebelum submission. Folder screenshot yang hanya berisi `.gitkeep` belum menjadi bukti visual aplikasi.

## Security dan Git

- Jangan commit `.env`, JWT secret, password, token, atau kredensial database.
- Gunakan `.env.example` hanya untuk nama variabel dan placeholder, tanpa secret nyata.
- `.gitignore` repository mengecualikan `.env`, `*.env`, dan binary `backend/api`.
- Periksa `git status` sebelum commit untuk memastikan file rahasia dan artefak build tidak ikut masuk.

## Catatan audit yang perlu ditindaklanjuti

1. Model `Customer` memiliki field `IsActive`, sedangkan definisi tabel `customers` pada `database/schema.sql` yang diperiksa belum mencantumkan kolom `is_active`. Pastikan skema database aktual konsisten dengan model sebelum membuat database baru dari schema.
2. File `backend/.env.example` yang ditampilkan pada output terminal tampak kosong. Isi dengan daftar nama variabel dan placeholder, tanpa nilai rahasia.
3. Pastikan base URL frontend dan `APP_PORT` backend sesuai dengan lingkungan eksekusi.
4. Screenshot aplikasi perlu ditambahkan ke `screenshots/`.
5. Dokumentasi endpoint mencerminkan route yang terdaftar; lihat catatan keterbatasan tiap endpoint pada dokumen API.

## Lisensi

Belum ditentukan.
