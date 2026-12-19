# PipoSmart REST API Documentation

Dokumentasi ini mengikuti route yang terdaftar pada `backend/internal/routes/routes.go` dan handler yang diperiksa. Base path: `/api/v1`.

## Konvensi

- Content type request JSON: `application/json`.
- Respons umumnya menggunakan struktur `success`, `message`, dan `data`. Beberapa handler mengembalikan variasi field sesuai implementasi.
- Endpoint selain `/health` dan `/auth/login` berada di dalam middleware JWT.
- Kirim token pada header:

```http
Authorization: Bearer <JWT_TOKEN>
```

- Parameter `:id` adalah ID numerik resource.
- Contoh host menggunakan `http://localhost:8081`. Sesuaikan dengan `APP_PORT`.

## Daftar endpoint

| Method | Path | Auth | Keterangan |
|---|---|---:|---|
| GET | `/health` | Tidak | Health check |
| POST | `/auth/login` | Tidak | Login |
| GET | `/auth/me` | Ya | Identitas pengguna dari token |
| GET | `/customers` | Ya | Daftar pelanggan |
| GET | `/customers/:id` | Ya | Detail pelanggan |
| POST | `/customers` | Ya | Tambah pelanggan |
| PUT | `/customers/:id` | Ya | Ubah pelanggan |
| PATCH | `/customers/:id/status` | Ya | Ubah status aktif pelanggan |
| GET | `/services` | Ya | Daftar layanan |
| GET | `/services/:id` | Ya | Detail layanan |
| POST | `/services` | Ya | Tambah layanan |
| PUT | `/services/:id` | Ya | Ubah layanan |
| PATCH | `/services/:id/status` | Ya | Ubah status aktif layanan |
| GET | `/dashboard/summary` | Ya | Ringkasan dashboard |
| GET | `/orders` | Ya | Daftar pesanan |
| GET | `/orders/:id` | Ya | Detail pesanan |
| POST | `/orders` | Ya | Buat pesanan |
| PATCH | `/orders/:id/status` | Ya | Ubah status pesanan |
| POST | `/orders/:id/payments` | Ya | Tambah pembayaran |
| GET | `/orders/:id/payments` | Ya | Riwayat pembayaran pesanan |

## 1. Health check

`GET /api/v1/health`

Publik. Contoh respons sukses:

```json
{
  "success": true,
  "message": "Pipo API is running"
}
```

## 2. Authentication

### Login

`POST /api/v1/auth/login`

Request:

```json
{
  "email": "admin@example.com",
  "password": "your-password"
}
```

Validasi handler: `email` wajib berformat email dan `password` wajib diisi.

Respons sukses HTTP 200 mengikuti bentuk:

```json
{
  "success": true,
  "message": "Login berhasil",
  "data": {
    "token": "<JWT_TOKEN>",
    "user": {
      "id": 1,
      "name": "Administrator",
      "email": "admin@example.com",
      "role": "admin"
    }
  }
}
```

Kemungkinan status berdasarkan handler:
- `200`: login berhasil.
- `400`: JSON atau format email/password tidak valid.
- `401`: email atau password salah.
- `403`: akun tidak aktif.
- `500`: kesalahan server.

Password diverifikasi menggunakan bcrypt. JWT ditandatangani dengan HS256 dan memiliki masa berlaku sesuai `JWT_EXPIRE_HOURS`.

### Current user

`GET /api/v1/auth/me`

Wajib JWT. Respons sukses:

```json
{
  "success": true,
  "message": "Identitas pengguna berhasil diverifikasi",
  "data": {
    "user_id": 1,
    "role": "admin"
  }
}
```

## 3. Customers

### Daftar pelanggan

`GET /api/v1/customers`

Wajib JWT. Respons sukses mengembalikan `data` berupa daftar pelanggan. Bentuk item mengikuti model Customer:

```json
{
  "id": 1,
  "name": "Pelanggan Contoh",
  "phone": "081234567890",
  "address": "Alamat pelanggan",
  "is_active": true,
  "created_at": "2026-12-19T10:00:00Z",
  "updated_at": "2026-12-19T10:00:00Z"
}
```

### Detail pelanggan

`GET /api/v1/customers/:id`

Contoh: `GET /api/v1/customers/1`

Status yang ditangani:
- `200`: ditemukan.
- `400`: ID tidak valid.
- `404`: pelanggan tidak ditemukan.
- `500`: kesalahan server.

### Tambah pelanggan

`POST /api/v1/customers`

Request:

```json
{
  "name": "Pelanggan Contoh",
  "phone": "081234567890",
  "address": "Alamat pelanggan"
}
```

`name` dan `phone` wajib. `address` opsional. Status sukses `201 Created`.

### Ubah pelanggan

`PUT /api/v1/customers/:id`

Request memakai field yang sama dengan tambah pelanggan. `name` dan `phone` wajib. Status sukses `200 OK`.

### Ubah status pelanggan

`PATCH /api/v1/customers/:id/status`

Request:

```json
{
  "is_active": false
}
```

Status sukses `200 OK`. Endpoint ini mengubah status aktif/nonaktif; bukan penghapusan permanen.

## 4. Services

### Daftar layanan

`GET /api/v1/services`

Wajib JWT. Data mengikuti model Service:

```json
{
  "id": 1,
  "name": "Cuci Kering",
  "description": "Contoh deskripsi",
  "price": "7000.00",
  "unit": "kg",
  "estimated_days": 2,
  "is_active": true
}
```

Nilai `unit` yang didefinisikan model/schema adalah `kg` atau `pcs`.

### Detail layanan

`GET /api/v1/services/:id`

Status sukses `200`. ID tidak valid menghasilkan `400`; kegagalan lookup ditangani handler sebagai `404`.

### Tambah layanan

`POST /api/v1/services`

Bentuk request mengikuti `ServiceInput` pada modul service. Field request lengkap perlu disamakan dengan definisi `ServiceInput` aktual sebelum contoh ini digunakan sebagai kontrak final. Field model yang tersedia: `name`, `description`, `price`, `unit`, `estimated_days`, dan `is_active` (status aktif default ditangani model/service).

### Ubah layanan

`PUT /api/v1/services/:id`

Bentuk request mengikuti `ServiceInput`. Status sukses `200`; ID tidak valid `400`; layanan tidak ditemukan `404`.

### Ubah status layanan

`PATCH /api/v1/services/:id/status`

Request:

```json
{
  "is_active": false
}
```

Status sukses `200`. Endpoint ini mengubah status aktif/nonaktif, bukan menghapus data secara permanen.

## 5. Dashboard

`GET /api/v1/dashboard/summary`

Wajib JWT. Respons sukses memiliki bentuk:

```json
{
  "success": true,
  "message": "Ringkasan dashboard berhasil diambil",
  "data": {}
}
```

Struktur rinci `data` mengikuti implementasi `dashboard.Service` dan repository; perlu dilengkapi dari file service/repository apabila dokumentasi field-level diperlukan.

## 6. Orders / Transactions

### Daftar pesanan

`GET /api/v1/orders`

Wajib JWT. Respons sukses mengembalikan daftar pesanan.

### Detail pesanan

`GET /api/v1/orders/:id`

Wajib JWT. ID harus berupa bilangan positif. Error transaksi dipetakan antara lain ke `400`, `404`, `409`, atau `500`.

### Buat pesanan

`POST /api/v1/orders`

Wajib JWT. `user_id` diambil dari token, bukan dari body.

Request:

```json
{
  "customer_id": 1,
  "pickup_date": "2026-12-21T10:00:00Z",
  "discount": "5000.00",
  "notes": "Catatan pesanan",
  "details": [
    {
      "service_id": 1,
      "quantity": "2.5"
    }
  ]
}
```

Aturan yang terlihat pada service:
- `customer_id` wajib valid dan pelanggan harus aktif.
- `details` harus berisi minimal satu item.
- `service_id` harus valid dan layanan harus aktif.
- `quantity` harus lebih besar dari nol.
- Diskon tidak boleh negatif atau melebihi subtotal.
- Harga layanan diambil dari data layanan di backend.
- Total dihitung dari subtotal dikurangi diskon.
- Pesanan baru memiliki status `pending`.
- Kode pesanan dibuat oleh backend.
- Riwayat status awal dicatat.

Status sukses `201 Created`.

### Ubah status pesanan

`PATCH /api/v1/orders/:id/status`

Request:

```json
{
  "status": "processing",
  "notes": "Pesanan mulai diproses"
}
```

Transisi status yang diizinkan oleh service:
- `pending` → `processing` atau `cancelled`
- `processing` → `ready` atau `cancelled`
- `ready` → `completed` atau `cancelled`

Aturan tambahan:
- Pesanan hanya dapat menjadi `completed` jika pembayaran sudah lunas.
- Pesanan tidak dapat dibatalkan jika sudah menerima pembayaran.
- Perubahan status dicatat dalam riwayat status.

## 7. Payments

### Tambah pembayaran

`POST /api/v1/orders/:id/payments`

Request:

```json
{
  "amount": "50000.00",
  "payment_method": "cash"
}
```

Metode pembayaran yang diterima: `cash`, `transfer`, `qris`.

Aturan:
- Jumlah pembayaran harus positif.
- Pesanan tidak boleh berstatus `cancelled`.
- Pembayaran tidak boleh melebihi sisa tagihan.
- Kode pembayaran dibuat oleh backend.
- Pembayaran yang berhasil dicatat dengan status `success`.

Status sukses `201 Created`.

### Riwayat pembayaran

`GET /api/v1/orders/:id/payments`

Wajib JWT. Mengembalikan daftar pembayaran milik pesanan yang diminta.

## Format error umum

Contoh bentuk error yang digunakan beberapa handler:

```json
{
  "success": false,
  "message": "Pesan kesalahan"
}
```

Handler transaksi menggunakan `data: null` pada respons error:

```json
{
  "success": false,
  "message": "Pesan kesalahan",
  "data": null
}
```

Pemetaan error transaksi:
- `400 Bad Request`: input, pembayaran, atau transisi status tidak valid.
- `404 Not Found`: pelanggan, layanan, atau pesanan tidak ditemukan.
- `409 Conflict`: overpayment, pesanan dibatalkan, pembayaran belum lunas untuk penyelesaian, atau pesanan yang sudah dibayar hendak dibatalkan.
- `500 Internal Server Error`: kesalahan tak terduga.

## Batasan dokumentasi dan hal yang perlu dicocokkan

1. Route tidak menyediakan endpoint DELETE untuk customers, services, atau orders.
2. Route tidak menyediakan endpoint pagination/search/filter secara eksplisit pada daftar yang diperiksa.
3. Contoh `ServiceInput` harus dicocokkan dengan definisi input dan validasi pada modul service.
4. Bentuk detail dashboard harus dicocokkan dengan dashboard service/repository.
5. Middleware JWT melindungi seluruh route selain health check dan login. Dokumentasi ini tidak menyatakan adanya role-based authorization pada setiap endpoint.
6. Dokumentasi ini disusun dari route dan handler yang tersedia; bukan hasil eksekusi ulang seluruh endpoint.
