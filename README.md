# Vann Store App

Aplikasi Flutter marketplace kerajinan tangan untuk 3 peran: **pembeli**, **penjual**, **admin**.
Backend: [vannstore-api](https://github.com/adnandwikurgaming/vannstore-api) (Laravel 13 + Sanctum, `/api/v1`).

Pembagian tugas & kontrak API: [`docs/PEMBAGIAN_TUGAS_FRONTEND.md` di repo backend](https://github.com/adnandwikurgaming/vannstore-api/blob/develop/docs/PEMBAGIAN_TUGAS_FRONTEND.md).

## Menjalankan

1. Jalankan backend (di folder `vannstore-api`):
   ```
   php artisan serve
   ```
2. Jalankan aplikasi:
   ```
   flutter pub get
   flutter run -d chrome
   ```
   Alamat API default: backend di VPS `http://43.173.48.210/api/v1`, jadi tidak perlu menjalankan backend sendiri. Untuk backend lokal tambahkan `--dart-define=API_BASE_URL=http://localhost:8000/api/v1` (Chrome) atau `http://10.0.2.2:8000/api/v1` (emulator Android).
   Port lain: tambahkan `--dart-define=API_BASE_URL=http://localhost:8001/api/v1`.
3. Di menu dev, tekan **Pembeli (Andi)** / **Admin** / **Penjual (Rina)** untuk masuk (password seeder: `password`).

> Menu dev dan tombol masuk cepat bersifat **sementara**. Hapus setelah layar login (Vania) dan Beranda (Febriani) di-merge.

## Struktur

```
lib/
  core/        api client, token, tema, router, format rupiah/tanggal
  models/      Category, Seller, Product, Order, Paginated
  shared/      widget bersama (VsButton, StatusPill, OrderTracker, ...)
  features/
    auth/ profile/        Vania
    catalog/              Febriani
    cart/ checkout/ orders/ admin/   Adnan
    seller/               Meily
  dev/         menu developer sementara
```

## Alur Git

- `main` = rilis, `develop` = integrasi. **Jangan push langsung** ke keduanya.
- Buat branch dari `develop`: `feature/fe-auth`, `feature/fe-catalog`, `feature/fe-seller`, ...
- Commit: Conventional Commits, mis. `feat(seller): daftar pesanan masuk`.
- Buka PR ke `develop`, minimal 1 anggota lain me-review.
- Jalankan `flutter analyze` sebelum push, harus bersih.
