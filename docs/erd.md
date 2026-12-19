# PipoSmart Database ERD

ERD berikut diturunkan dari foreign key pada `database/schema.sql`. Database: `pipo_db`, MySQL 8.0+.

## Entity Relationship Diagram

```mermaid
erDiagram
    roles ||--o{ users : assigns
    users ||--o{ orders : creates
    customers ||--o{ orders : owns
    orders ||--|{ order_details : contains
    services ||--o{ order_details : referenced_by
    orders ||--o{ payments : receives
    users ||--o{ payments : receives_as_staff
    orders ||--o{ order_status_histories : records
    users ||--o{ order_status_histories : changes
    users ||--o{ expenses : records
    users ||--o{ activity_logs : performs

    roles {
        BIGINT id PK
        VARCHAR name UK
        VARCHAR description
        TIMESTAMP created_at
    }

    users {
        BIGINT id PK
        BIGINT role_id FK
        VARCHAR name
        VARCHAR email UK
        VARCHAR password
        VARCHAR phone
        BOOLEAN is_active
        TIMESTAMP created_at
        TIMESTAMP updated_at
    }

    customers {
        BIGINT id PK
        VARCHAR name
        VARCHAR phone
        TEXT address
        TIMESTAMP created_at
        TIMESTAMP updated_at
    }

    services {
        BIGINT id PK
        VARCHAR name
        TEXT description
        DECIMAL price
        ENUM unit
        INT estimated_days
        BOOLEAN is_active
        TIMESTAMP created_at
        TIMESTAMP updated_at
    }

    orders {
        BIGINT id PK
        VARCHAR order_code UK
        BIGINT customer_id FK
        BIGINT user_id FK
        DATETIME order_date
        DATETIME pickup_date
        DECIMAL subtotal
        DECIMAL discount
        DECIMAL total_amount
        TEXT notes
        ENUM status
        TIMESTAMP created_at
        TIMESTAMP updated_at
    }

    order_details {
        BIGINT id PK
        BIGINT order_id FK
        BIGINT service_id FK
        VARCHAR service_name
        DECIMAL quantity
        ENUM unit
        DECIMAL unit_price
        DECIMAL subtotal
        TIMESTAMP created_at
    }

    payments {
        BIGINT id PK
        BIGINT order_id FK
        VARCHAR payment_code UK
        DECIMAL amount
        ENUM payment_method
        ENUM payment_status
        DATETIME paid_at
        BIGINT received_by FK
        TIMESTAMP created_at
    }

    order_status_histories {
        BIGINT id PK
        BIGINT order_id FK
        BIGINT user_id FK
        ENUM status
        TEXT notes
        TIMESTAMP created_at
    }

    expenses {
        BIGINT id PK
        BIGINT user_id FK
        VARCHAR category
        TEXT description
        DECIMAL amount
        DATE expense_date
        TIMESTAMP created_at
    }

    activity_logs {
        BIGINT id PK
        BIGINT user_id FK
        VARCHAR action
        VARCHAR entity
        BIGINT entity_id
        TEXT description
        TIMESTAMP created_at
    }
```

## Ringkasan relasi

| Relasi | Kardinalitas | Keterangan |
|---|---|---|
| roles → users | 1:N | Satu role dapat dimiliki banyak user |
| users → orders | 1:N | User membuat pesanan |
| customers → orders | 1:N | Customer dapat memiliki banyak pesanan |
| orders → order_details | 1:N | Pesanan memiliki detail item |
| services → order_details | 1:N | Layanan dapat digunakan pada banyak detail pesanan |
| orders → payments | 1:N | Pesanan dapat menerima beberapa pembayaran |
| users → payments | 1:N | User tercatat sebagai penerima pembayaran |
| orders → order_status_histories | 1:N | Pesanan memiliki riwayat status |
| users → order_status_histories | 1:N | User melakukan perubahan status |
| users → expenses | 1:N | User mencatat pengeluaran |
| users → activity_logs | 1:N | User menghasilkan catatan aktivitas |

## Catatan penting konsistensi schema

- ERD di atas mengikuti foreign key yang tertulis pada `database/schema.sql`.
- Model Go `Customer` memiliki field `IsActive`, tetapi definisi tabel `customers` pada SQL schema yang diperiksa tidak memiliki kolom `is_active`. Ini adalah ketidaksesuaian yang harus diverifikasi terhadap database aktual sebelum schema digunakan untuk instalasi baru.
- Tabel `expenses` dan `activity_logs` ada pada schema SQL. Keberadaan tabel tidak dengan sendirinya membuktikan bahwa seluruh fitur terkait telah tersedia pada UI/API.
- `schema.sql` berisi perintah drop tabel sebelum create table. Backup data sebelum menjalankan ulang.
