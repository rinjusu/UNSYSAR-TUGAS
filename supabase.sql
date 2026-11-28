-- ==========================================
-- 1. TABEL MASTER (REFERENSI)
-- ==========================================

CREATE TABLE kategori (
    id_kategori SERIAL PRIMARY KEY,
    nama_kategori VARCHAR(100) NOT NULL
);

CREATE TABLE penerbit (
    id_penerbit SERIAL PRIMARY KEY,
    nama_penerbit VARCHAR(150) NOT NULL,
    kota VARCHAR(100)
);

CREATE TABLE pengarang (
    id_pengarang SERIAL PRIMARY KEY,
    nama_pengarang VARCHAR(150) NOT NULL
);

-- ==========================================
-- 2. TABEL BUKU & RELASI M:N PENGARANG
-- ==========================================

CREATE TABLE buku (
    id_buku SERIAL PRIMARY KEY,
    isbn VARCHAR(20) UNIQUE NOT NULL,
    judul VARCHAR(255) NOT NULL,
    id_kategori INT REFERENCES kategori(id_kategori) ON DELETE SET NULL,
    id_penerbit INT REFERENCES penerbit(id_penerbit) ON DELETE SET NULL,
    tahun_terbit INT,
    stok_total INT NOT NULL DEFAULT 1,
    stok_tersedia INT NOT NULL DEFAULT 1,
    lokasi_rak VARCHAR(50)
);

CREATE TABLE buku_pengarang (
    id_buku INT REFERENCES buku(id_buku) ON DELETE CASCADE,
    id_pengarang INT REFERENCES pengarang(id_pengarang) ON DELETE CASCADE,
    PRIMARY KEY (id_buku, id_pengarang)
);

-- ==========================================
-- 3. TABEL PENGGUNA (MAHASISWA & PETUGAS)
-- ==========================================

CREATE TABLE mahasiswa (
    id_mahasiswa SERIAL PRIMARY KEY,
    nim VARCHAR(20) UNIQUE NOT NULL,
    nama VARCHAR(150) NOT NULL,
    prodi VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    status_akun VARCHAR(20) DEFAULT 'Aktif'
);

CREATE TABLE petugas (
    id_petugas SERIAL PRIMARY KEY,
    nip VARCHAR(30) UNIQUE NOT NULL,
    nama_petugas VARCHAR(150) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    jabatan VARCHAR(100) DEFAULT 'Staf Sirkulasi'
);

-- ==========================================
-- 4. TABEL TRANSAKSI PEMINJAMAN & DETAIL
-- ==========================================

CREATE TABLE peminjaman (
    id_peminjaman SERIAL PRIMARY KEY,
    kode_transaksi VARCHAR(30) UNIQUE NOT NULL,
    id_mahasiswa INT REFERENCES mahasiswa(id_mahasiswa) ON DELETE CASCADE,
    id_petugas INT REFERENCES petugas(id_petugas) ON DELETE SET NULL,
    tanggal_pinjam DATE NOT NULL,
    tanggal_jatuh_tempo DATE NOT NULL,
    tanggal_kembali DATE,
    status_pinjam VARCHAR(30) NOT NULL DEFAULT 'Dipinjam', -- 'Dipinjam', 'Dikembalikan', 'Terlambat'
    denda INT NOT NULL DEFAULT 0
);

CREATE TABLE detail_peminjaman (
    id_detail SERIAL PRIMARY KEY,
    id_peminjaman INT REFERENCES peminjaman(id_peminjaman) ON DELETE CASCADE,
    id_buku INT REFERENCES buku(id_buku) ON DELETE RESTRICT,
    jumlah INT NOT NULL DEFAULT 1,
    kondisi_kembali VARCHAR(50) DEFAULT 'Baik'
);

-- ==========================================
-- 5. DATA AWAL (SEED DATA SINKRON UNSYSAR)
-- ==========================================

INSERT INTO kategori (nama_kategori) VALUES
('Basis Data'),
('Pemrograman'),
('Jaringan Komputer'),
('Sistem Operasi'),
('Matematika & Logika'),
('Sistem Informasi');

INSERT INTO penerbit (nama_penerbit, kota) VALUES
('Informatika Bandung', 'Bandung'),
('Andi Offset', 'Yogyakarta'),
('Erlangga', 'Jakarta'),
('Gramedia Pustaka Utama', 'Jakarta');

INSERT INTO pengarang (nama_pengarang) VALUES
('Fathansyah'),
('Abdul Kadir'),
('Andrew S. Tanenbaum'),
('Herbert Bos'),
('Rinaldi Munir'),
('Jogiyanto HM'),
('Onno W. Purbo');

INSERT INTO buku (isbn, judul, id_kategori, id_penerbit, tahun_terbit, stok_total, stok_tersedia, lokasi_rak) VALUES
('978-602-1514-91-7', 'Konsep dan Implementasi Basis Data', 1, 1, 2022, 10, 10, 'Rak A-01'),
('978-979-29-5123-4', 'Pemrograman Web Modern', 2, 2, 2023, 12, 11, 'Rak A-02'),
('978-602-6232-11-3', 'Matematika Diskrit', 5, 1, 2021, 7, 6, 'Rak B-01'),
('978-0-13-359162-0', 'Sistem Operasi Modern', 4, 3, 2022, 5, 5, 'Rak A-03'),
('978-979-29-6789-1', 'Analisis dan Desain Sistem Informasi', 6, 2, 2021, 8, 8, 'Rak C-01'),
('978-602-04-8912-5', 'Jaringan Komputer dan Keamanan Siber', 3, 4, 2023, 6, 6, 'Rak A-04');

-- Relasi M:N Buku - Pengarang (termasuk multi-pengarang)
INSERT INTO buku_pengarang (id_buku, id_pengarang) VALUES
(1, 1), (1, 2), -- Konsep dan Implementasi Basis Data (2 pengarang)
(2, 2),         -- Pemrograman Web Modern
(3, 5),         -- Matematika Diskrit
(4, 3), (4, 4), -- Sistem Operasi Modern (2 pengarang)
(5, 6),         -- Analisis dan Desain Sistem Informasi
(6, 7);         -- Jaringan Komputer

INSERT INTO mahasiswa (nim, nama, prodi, email, password) VALUES
('2211101234', 'Budi Santoso', 'Teknik Informatika', 'budi.santoso@student.walisongo.ac.id', 'mhs123'),
('2211202101', 'Ahmad Fauzi', 'Manajemen', 'ahmad.fauzi@student.walisongo.ac.id', 'mhs123'),
('2211303015', 'Dewi Lestari', 'Akuntansi', 'dewi.lestari@student.walisongo.ac.id', 'mhs123'),
('2311102007', 'Putri Maharani', 'Sistem Informasi', 'putri.maharani@student.walisongo.ac.id', 'mhs123');

INSERT INTO petugas (nip, nama_petugas, email, password, jabatan) VALUES
('198805122015031002', 'Hendra Wijaya, S.Kom.', 'hendra.petugas@walisongo.ac.id', 'admin123', 'Kepala Sirkulasi'),
('199211082019032005', 'Siti Aminah, S.I.Pust.', 'siti.petugas@walisongo.ac.id', 'admin123', 'Pustakawan Layanan');

-- Transaksi Peminjaman (termasuk riwayat denda Rp24.000 & pinjaman aktif Putri Maharani)
INSERT INTO peminjaman (id_peminjaman, kode_transaksi, id_mahasiswa, id_petugas, tanggal_pinjam, tanggal_jatuh_tempo, tanggal_kembali, status_pinjam, denda) VALUES
(1, 'TR-2026-001', 1, 1, '2026-09-01', '2026-09-08', '2026-09-16', 'Dikembalikan', 16000),
(2, 'TR-2026-002', 2, 2, '2026-10-02', '2026-10-09', '2026-10-13', 'Dikembalikan', 8000),
(7, 'TR-2026-007', 4, 1, '2026-10-25', '2026-11-01', NULL, 'Dipinjam', 0);

-- Reset sequence id_peminjaman agar insert berikutnya mulai dari 8
SELECT setval('peminjaman_id_peminjaman_seq', (SELECT MAX(id_peminjaman) FROM peminjaman));

INSERT INTO detail_peminjaman (id_peminjaman, id_buku, jumlah, kondisi_kembali) VALUES
(1, 1, 1, 'Baik'),
(2, 5, 1, 'Baik'),
(7, 2, 1, 'Baik'), -- Pemrograman Web Modern (stok jadi 11/12)
(7, 3, 1, 'Baik'); -- Matematika Diskrit (stok jadi 6/7)