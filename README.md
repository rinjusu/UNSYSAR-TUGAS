# UNSYSAR — Sistem Informasi Perpustakaan

Aplikasi web manajemen perpustakaan kampus (sirkulasi peminjaman, katalog buku, data master, dan simulasi smart locker) yang dibangun dengan HTML, Tailwind CSS, Vanilla JavaScript, dan Supabase. **[Proyek Kuliah]**

## Fitur Utama

- **Portal Mahasiswa (`mahasiswa/`)**:
  - Katalog & pencarian buku serta pengajuan peminjaman mandiri (`katalog-peminjaman.html`).
  - Pemantauan jadwal pengembalian, status jatuh tempo, dan perpanjangan pinjaman (`jadwal-pengembalian.html`).
- **Panel Petugas (`petugas/`)**:
  - Dashboard ringkasan operasional, statistik koleksi, tren peminjaman, dan aktivitas sirkulasi (`dashboard.html`).
  - Manajemen katalog & inventaris buku (`katalog-buku.html`).
  - Pengelolaan transaksi peminjaman, pengembalian, dan perhitungan denda keterlambatan (`sirkulasi.html`).
  - Pengelolaan data master: mahasiswa, petugas, kategori, penerbit, dan pengarang (`data-master.html`).
  - Simulasi verifikasi akses & penugasan Smart Locker (`akses-loker.html`).

## Cloud dan Kode

- **Frontend**: HTML, CSS (`css/theme.css`), Tailwind CSS (CDN), Vanilla JavaScript (`js/`)
- **Database**: Supabase (PostgreSQL) — skema & data awal tersedia di [`supabase.sql`](supabase.sql)
- **Hosting**: Vercel (`vercel.json`)

## Menjalankan Proyek

1. Buat project baru di Supabase, lalu jalankan isi [`supabase.sql`](supabase.sql) di **Supabase SQL Editor** untuk membuat tabel dan data demo.
2. Sesuaikan `SUPABASE_URL` dan `SUPABASE_ANON_KEY` di [`js/supabase-config.js`](js/supabase-config.js) dengan kredensial project Supabase Anda.
3. Jalankan server lokal (misalnya `python3 -m http.server 8000`) lalu buka `index.html`.
4. Daftar akun demo tersedia di [`AKUN-DEMO.md`](AKUN-DEMO.md).

## Catatan Keamanan & Penggunaan

- Proyek ini dibuat khusus untuk keperluan **tugas kuliah / demo akademik**.
- Sistem login pada proyek ini menggunakan autentikasi sederhana berbasis tabel ERD (`mahasiswa` dan `petugas`) serta penyimpanan sesi di `localStorage` tanpa Supabase Auth dan tanpa Row Level Security (RLS), sehingga **tidak ditujukan untuk lingkungan produksi** tanpa penyesuaian keamanan lebih lanjut.
- Seluruh data mahasiswa, petugas, email, dan transaksi pada [`supabase.sql`](supabase.sql) merupakan **data fiktif (dummy)** untuk keperluan simulasi.

## Lisensi, Aset & Disclaimer

- **Kode Sumber**: Dilisensikan di bawah [Lisensi MIT](LICENSE).
- **Aset & Merek Pihak Ketiga**: Segala logo, nama institusi (termasuk UIN Walisongo Semarang), ikon, font, atau media eksternal pihak ketiga yang direferensikan dalam repositori ini tidak termasuk dalam Lisensi MIT dan tetap menjadi hak milik masing-masing pemegang haknya.
- **Non-Afiliasi**: Proyek ini adalah karya tugas kuliah independen dan **tidak berafiliasi secara resmi** dengan UPT Perpustakaan maupun pihak UIN Walisongo Semarang.
