# Catatan Keuangan Pribadi

Aplikasi Catatan Keuangan Pribadi - Tugas Akhir PMLP

## Tech Stack

### Backend
- **Framework**: Laravel 10
- **Authentication**: JWT Auth (tymon/jwt-auth)
- **Database**: SQLite
- **API**: RESTful API

### Frontend
- **Framework**: Flutter
- **State Management**: flutter_bloc
- **HTTP Client**: http package
- **Local Storage**: shared_preferences

## Database Schema

### Tables (2 table berelasi):
1. **categories** - Kategori transaksi (income/expense)
2. **transactions** - Data transaksi keuangan

Relasi: `categories` hasMany `transactions` (One-to-Many)

## API Endpoints

### Auth
| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | /api/register | Register user baru |
| POST | /api/login | Login user |
| POST | /api/logout | Logout user |
| GET | /api/me | Get user profile |

### Categories (CRUD)
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | /api/categories | List semua kategori |
| POST | /api/categories | Tambah kategori |
| GET | /api/categories/{id} | Detail kategori |
| PUT | /api/categories/{id} | Update kategori |
| DELETE | /api/categories/{id} | Hapus kategori |

### Transactions (CRUD)
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | /api/transactions | List semua transaksi |
| POST | /api/transactions | Tambah transaksi |
| GET | /api/transactions/{id} | Detail transaksi |
| PUT | /api/transactions/{id} | Update transaksi |
| DELETE | /api/transactions/{id} | Hapus transaksi |
| GET | /api/transactions-summary | Ringkasan keuangan |

## Cara Menjalankan

### Backend
```bash
cd backend
composer install
cp .env.example .env
php artisan key:generate
php artisan jwt:secret
touch database/database.sqlite
php artisan migrate
php artisan serve
```

### Frontend
```bash
cd frontend
flutter pub get
flutter run
```

> **Note**: Jika menggunakan emulator Android, base URL sudah diset ke `10.0.2.2:8000`. 
> Untuk device fisik, ganti IP di `lib/services/api_service.dart`.

## Fitur
- ✅ Register & Login dengan JWT Authentication
- ✅ Logout
- ✅ CRUD Kategori (Pemasukan / Pengeluaran)
- ✅ CRUD Transaksi
- ✅ Dashboard ringkasan keuangan (total saldo, pemasukan, pengeluaran)
- ✅ State management menggunakan flutter_bloc
