# Daftar Akun & Password Demo — UNSYSAR

Sumber data: [`supabase.sql`](supabase.sql)

## 1. Akun Petugas

Password default semua petugas: **`admin123`**

| Username | Nama Petugas | Jabatan | Password |
| :--- | :--- | :--- | :--- |
| `rina.w` | Rina Wulandini | Kepala Sirkulasi | `admin123` |
| `andi.s` | Andi Saputra | Pustakawan Layanan | `admin123` |
| `maya.s` | Maya Sari | Staf Sirkulasi | `admin123` |
| `hendra.g` | Hendra Gunawan | Staf Sirkulasi | `admin123` |
| `lestari.h` | Lestari Handayani | Staf Sirkulasi | `admin123` |

## 2. Akun Mahasiswa

Password default semua mahasiswa: **`mhs123`**  
PIN Loker default semua mahasiswa: **`123456`**

| NIM | Nama | Program Studi | Email | Password | PIN Loker |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `2211101234` | Budi Santoso | Teknik Informatika | `budi.santoso@student.walisongo.ac.id` | `mhs123` | `123456` |
| `2211101235` | Siti Nurhaliza | Sistem Informasi | `siti.nurhaliza@student.walisongo.ac.id` | `mhs123` | `123456` |
| `2211202101` | Ahmad Fauzi | Manajemen | `ahmad.fauzi@student.walisongo.ac.id` | `mhs123` | `123456` |
| `2211303015` | Dewi Lestari | Akuntansi | `dewi.lestari@student.walisongo.ac.id` | `mhs123` | `123456` |
| `2311101002` | Rizky Pratama | Teknik Informatika | `rizky.pratama@student.walisongo.ac.id` | `mhs123` | `123456` |
| `2311102007` | Putri Maharani | Sistem Informasi | `putri.maharani@student.walisongo.ac.id` | `mhs123` | `123456` |

## Catatan

- **Login bersamaan:** Sesi petugas dan mahasiswa disimpan terpisah di `localStorage`, sehingga keduanya bisa login bersamaan di satu browser.
- **Reset data demo:** Jika ingin mengembalikan transaksi peminjaman, stok buku, dan loker ke kondisi awal sebelum presentasi, jalankan query berikut di Supabase SQL Editor:
  ```sql
  SELECT reset_demo_data();
  ```
- **Catatan Braga-Preloved:** Proyek Braga-Preloved memakai Supabase Auth, jadi tidak ada akun/password bawaan di dalam kode. Untuk cek akun atau reset password-nya, buka **Supabase Dashboard → Authentication → Users** (atau daftar akun baru lewat `register.html`).
