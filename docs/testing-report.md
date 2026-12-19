# PipoSmart Testing & Quality Assurance Report

**Dasar laporan:** riwayat pengerjaan dan output terminal yang tersedia sampai 19 Desember 2026. Laporan ini tidak menjalankan ulang pengujian.

## 1. Bukti teknis yang tercatat

| Area | Bukti yang tersedia | Status dokumentasi |
|---|---|---|
| Flutter formatting | `dart format` berhasil memformat `dashboard_page.dart` dan `main.dart` | Tercatat berhasil |
| Flutter static analysis | `flutter analyze` menghasilkan `No issues found! (ran in 17.6s)` | Lulus pada eksekusi yang dilaporkan |
| Backend Gin | Log sebelumnya menunjukkan route health terdaftar dan server mulai listen pada port 8080 | Server pernah berhasil dijalankan |
| Database | Pengguna melaporkan query SQL berhasil dieksekusi melalui phpMyAdmin | Eksekusi query pernah berhasil |
| Dashboard API | Riwayat sebelumnya mencatat respons summary dengan nilai awal nol dan daftar status kosong | Respons pernah diterima |

## 2. Pengujian fungsional yang dilaporkan pengembang

Pengembang menyatakan pengujian frontend, backend/API, database, security, dan error handling telah dilakukan selama proses pengembangan dan tidak perlu diulang untuk tahap dokumentasi.

Detail test case, tanggal pelaksanaan per kasus, data uji, expected result, actual result, dan bukti screenshot belum seluruhnya tersedia pada catatan yang diperiksa. Oleh karena itu laporan ini tidak membuat klaim PASS per endpoint atau per skenario yang tidak memiliki bukti rinci.

Isi tabel berikut dari catatan pengujian asli jika tersedia:

| ID | Modul/skenario | Expected result | Actual result | Bukti |
|---|---|---|---|---|
| FT-01 | Login dan validasi | Isi berdasarkan hasil uji asli | Isi berdasarkan hasil uji asli | Screenshot/log |
| FT-02 | CRUD pelanggan/layanan | Isi berdasarkan hasil uji asli | Isi berdasarkan hasil uji asli | Screenshot/log |
| FT-03 | Transaksi dan pembayaran | Isi berdasarkan hasil uji asli | Isi berdasarkan hasil uji asli | Screenshot/log |
| FT-04 | Perubahan status pesanan | Isi berdasarkan hasil uji asli | Isi berdasarkan hasil uji asli | Screenshot/log |
| FT-05 | Logout dan kembali ke login | Isi berdasarkan hasil uji asli | Isi berdasarkan hasil uji asli | Screenshot |
| BT-01 | REST API dan JWT | Isi berdasarkan hasil uji asli | Isi berdasarkan hasil uji asli | Postman/log |
| DB-01 | Query dan relasi database | Isi berdasarkan hasil uji asli | Isi berdasarkan hasil uji asli | SQL/phpMyAdmin |
| SEC-01 | Password hashing dan validasi | Isi berdasarkan hasil uji asli | Isi berdasarkan hasil uji asli | Bukti kode/log |

## 3. Pemeriksaan kode yang terdokumentasi

- Login memvalidasi email dan password, memeriksa akun aktif, membandingkan password menggunakan bcrypt, dan membuat JWT HS256.
- Middleware JWT diterapkan pada route terproteksi.
- CORS dikonfigurasi untuk origin lokal `localhost:8080` dan `127.0.0.1:8080`.
- Handler pelanggan, layanan, dan transaksi memiliki respons validasi/error dengan beberapa HTTP status code.
- Transaction handler mencatat beberapa error melalui `log.Printf`.

## 4. Temuan audit yang belum boleh dianggap lulus

1. Model `Customer` memiliki `IsActive`, tetapi SQL schema `customers` belum mendefinisikan `is_active`.
2. Pencarian kode Go tidak menemukan `AutoMigrate`, `CreateTable`, atau migration runner. SQL schema adalah skrip pembuatan tabel yang tersedia.
3. File `backend/.env.example` tampak kosong pada output terminal.
4. Screenshot aplikasi belum ditambahkan ke folder `screenshots/`.
5. Dokumentasi route tidak menunjukkan endpoint DELETE permanen atau endpoint pagination/search/filter.

## 5. Kesimpulan

Bukti yang tersedia mendukung bahwa Flutter formatting dan static analysis berhasil pada eksekusi yang dicatat, backend Gin pernah berhasil dijalankan, dan query SQL pernah berhasil dieksekusi. Pengujian fungsional lainnya dilaporkan telah dilakukan oleh pengembang, tetapi rincian hasil per skenario perlu dilengkapi dari bukti pengujian asli agar laporan formal dapat diaudit.
