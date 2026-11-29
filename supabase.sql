-- =====================================================================
--  UNSYSAR - Skema database Supabase (PostgreSQL)
--  Disinkronkan dengan ERD + laporan db_perpustakaan (9 tabel).
--  Jalankan SEKALI di Supabase SQL Editor pada project baru/kosong.
--
--  Catatan: kolom bertanda [APP] bukan bagian ERD laporan; ditambahkan
--  hanya karena dibutuhkan fitur web (login, loker, denda, perpanjangan).
-- =====================================================================

DROP TABLE IF EXISTS akses_loker, loker, buku_pengarang, detail_peminjaman,
                     peminjaman, buku, petugas, mahasiswa,
                     pengarang, kategori, penerbit CASCADE;

-- ---------------------------------------------------------------------
-- 1. TABEL MASTER
-- ---------------------------------------------------------------------
CREATE TABLE mahasiswa (
    nim            VARCHAR(15)  PRIMARY KEY,
    nama           VARCHAR(100) NOT NULL,
    program_studi  VARCHAR(50)  NOT NULL,
    alamat         VARCHAR(200),
    nomor_telepon  VARCHAR(15),
    email          VARCHAR(150) UNIQUE,                 -- [APP]
    password       VARCHAR(255) NOT NULL DEFAULT 'mhs123', -- [APP]
    pin_loker      VARCHAR(6),                          -- [APP]
    status_akun    VARCHAR(20)  NOT NULL DEFAULT 'Aktif'   -- [APP]
);

CREATE TABLE petugas (
    id_petugas    SERIAL       PRIMARY KEY,
    nama_petugas  VARCHAR(100) NOT NULL,
    username      VARCHAR(30)  NOT NULL UNIQUE,
    password      VARCHAR(255) NOT NULL DEFAULT 'admin123', -- [APP]
    jabatan       VARCHAR(100) NOT NULL DEFAULT 'Staf Sirkulasi' -- [APP]
);

CREATE TABLE penerbit (
    id_penerbit      SERIAL       PRIMARY KEY,
    nama_penerbit    VARCHAR(100) NOT NULL,
    alamat_penerbit  VARCHAR(200)
);

CREATE TABLE kategori (
    id_kategori    SERIAL      PRIMARY KEY,
    nama_kategori  VARCHAR(50) NOT NULL
);

CREATE TABLE pengarang (
    id_pengarang    SERIAL       PRIMARY KEY,
    nama_pengarang  VARCHAR(100) NOT NULL
);

-- ---------------------------------------------------------------------
-- 2. BUKU & RELASI M:N PENGARANG
-- ---------------------------------------------------------------------
CREATE TABLE buku (
    id_buku        SERIAL       PRIMARY KEY,
    id_kategori    INT          NOT NULL REFERENCES kategori(id_kategori),
    id_penerbit    INT          NOT NULL REFERENCES penerbit(id_penerbit),
    judul          VARCHAR(200) NOT NULL,
    isbn           VARCHAR(20)  NOT NULL UNIQUE,
    tahun_terbit   INT          NOT NULL,
    jumlah_stok    INT          NOT NULL DEFAULT 0,
    stok_tersedia  INT          NOT NULL DEFAULT 0,   -- [APP] = jumlah_stok - buku yang sedang dipinjam
    lokasi_rak     VARCHAR(50)                        -- [APP]
);

CREATE TABLE buku_pengarang (
    id_buku       INT NOT NULL REFERENCES buku(id_buku)           ON DELETE CASCADE,
    id_pengarang  INT NOT NULL REFERENCES pengarang(id_pengarang) ON DELETE CASCADE,
    PRIMARY KEY (id_buku, id_pengarang)
);

-- ---------------------------------------------------------------------
-- 3. TRANSAKSI PEMINJAMAN
-- ---------------------------------------------------------------------
CREATE TABLE peminjaman (
    id_peminjaman        SERIAL      PRIMARY KEY,
    nim                  VARCHAR(15) NOT NULL REFERENCES mahasiswa(nim),
    id_petugas           INT         REFERENCES petugas(id_petugas), -- boleh NULL: booking mandiri mahasiswa belum diproses petugas
    tanggal_peminjaman   DATE        NOT NULL,
    tanggal_jatuh_tempo  DATE        NOT NULL,
    status               VARCHAR(20) NOT NULL DEFAULT 'Dipinjam'
                         CHECK (status IN ('Dipinjam', 'Kembali')),
    kode_transaksi       VARCHAR(30) UNIQUE,                    -- [APP]
    tanggal_kembali      DATE,                                  -- [APP] ringkasan header
    denda                INT         NOT NULL DEFAULT 0,        -- [APP] ringkasan header
    jumlah_perpanjangan  INT         NOT NULL DEFAULT 0
                         CHECK (jumlah_perpanjangan BETWEEN 0 AND 1) -- [APP]
);

CREATE TABLE detail_peminjaman (
    id_detail                    SERIAL        PRIMARY KEY,
    id_peminjaman                INT           NOT NULL REFERENCES peminjaman(id_peminjaman) ON DELETE CASCADE,
    id_buku                      INT           NOT NULL REFERENCES buku(id_buku),
    tanggal_pengembalian_aktual  DATE,
    jumlah_denda                 DECIMAL(10,0) NOT NULL DEFAULT 0,
    jumlah                       INT           NOT NULL DEFAULT 1,      -- [APP]
    kondisi_kembali              VARCHAR(50)   DEFAULT 'Baik'          -- [APP]
);

-- ---------------------------------------------------------------------
-- 4. SMART LOCKER (fitur tambahan web, di luar 9 tabel ERD)
-- ---------------------------------------------------------------------
CREATE TABLE loker (
    id_loker     VARCHAR(10) PRIMARY KEY,
    is_occupied  BOOLEAN     NOT NULL DEFAULT FALSE,
    nim          VARCHAR(15) REFERENCES mahasiswa(nim) ON DELETE SET NULL,
    updated_at   TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE akses_loker (
    id_akses     BIGSERIAL   PRIMARY KEY,
    nim          VARCHAR(15) REFERENCES mahasiswa(nim) ON DELETE SET NULL,
    id_loker     VARCHAR(10) REFERENCES loker(id_loker) ON DELETE SET NULL,
    waktu_akses  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    status_akses VARCHAR(30) NOT NULL
);

INSERT INTO loker (id_loker)
SELECT 'L-' || LPAD(n::TEXT, 2, '0') FROM GENERATE_SERIES(1, 80) AS n;

-- =====================================================================
-- 5. DATA AWAL (sama dengan data pada laporan db_perpustakaan)
-- =====================================================================
INSERT INTO mahasiswa (nim, nama, program_studi, alamat, nomor_telepon, email, pin_loker) VALUES
('2211101234','Budi Santoso',   'Teknik Informatika','Jl. Merdeka No. 12', '081234567801','budi.santoso@student.walisongo.ac.id',  '123456'),
('2211101235','Siti Nurhaliza', 'Sistem Informasi',  'Jl. Kenanga No. 5',  '081234567802','siti.nurhaliza@student.walisongo.ac.id','123456'),
('2211202101','Ahmad Fauzi',    'Manajemen',         'Jl. Melati No. 8',   '081234567803','ahmad.fauzi@student.walisongo.ac.id',   '123456'),
('2211303015','Dewi Lestari',   'Akuntansi',         'Jl. Anggrek No. 20', '081234567804','dewi.lestari@student.walisongo.ac.id',  '123456'),
('2311101002','Rizky Pratama',  'Teknik Informatika','Jl. Cendana No. 3',  '081234567805','rizky.pratama@student.walisongo.ac.id', '123456'),
('2311102007','Putri Maharani', 'Sistem Informasi',  'Jl. Dahlia No. 15',  '081234567806','putri.maharani@student.walisongo.ac.id','123456');

INSERT INTO petugas (nama_petugas, username, jabatan) VALUES
('Rina Wulandini',    'rina.w',    'Kepala Sirkulasi'),
('Andi Saputra',      'andi.s',    'Pustakawan Layanan'),
('Maya Sari',         'maya.s',    'Staf Sirkulasi'),
('Hendra Gunawan',    'hendra.g',  'Staf Sirkulasi'),
('Lestari Handayani', 'lestari.h', 'Staf Sirkulasi');

INSERT INTO penerbit (nama_penerbit, alamat_penerbit) VALUES
('Penerbit Informatika','Bandung'),('Erlangga','Jakarta'),
('Gramedia Pustaka Utama','Jakarta'),('Andi Offset','Yogyakarta'),
('Salemba Teknika','Jakarta');

INSERT INTO kategori (nama_kategori) VALUES
('Basis Data'),('Pemrograman'),('Jaringan Komputer'),
('Matematika dan Statistika'),('Bisnis dan Manajemen');

INSERT INTO pengarang (nama_pengarang) VALUES
('Andi Kurniawan'),('Sinta Dewi'),('Bambang Prasetyo'),
('Ratna Puspitasari'),('Agus Setiawan'),('Yuni Astuti');

-- stok_tersedia = jumlah_stok - buku yang masih dipinjam (buku 3, 7, 9, 10)
INSERT INTO buku (id_kategori, id_penerbit, judul, isbn, tahun_terbit, jumlah_stok, stok_tersedia, lokasi_rak) VALUES
(1,1,'Basis Data Relasional',                   '978-602-6232-001-1',2018,10,10,'Rak A-01'),
(1,1,'Konsep dan Implementasi Basis Data',      '978-602-6232-002-8',2020, 8, 8,'Rak A-01'),
(2,1,'Pemrograman Web dengan PHP dan MySQL',    '978-602-6232-003-5',2019,12,11,'Rak A-02'),
(2,4,'Algoritma dan Pemrograman dalam Bahasa C','978-979-731-501-2',2017, 6, 6,'Rak A-02'),
(3,5,'Jaringan Komputer',                       '978-979-678-801-9',2016, 3, 3,'Rak A-03'),
(3,5,'Sistem Operasi Modern',                   '978-979-678-802-6',2018, 4, 4,'Rak A-03'),
(4,2,'Matematika Diskrit',                      '978-602-298-101-6',2019, 7, 6,'Rak B-01'),
(4,2,'Statistika untuk Bisnis',                 '978-602-298-102-3',2020, 6, 6,'Rak B-01'),
(5,3,'Pengantar Manajemen',                     '978-602-038-101-4',2018, 9, 8,'Rak C-01'),
(5,3,'Sistem Informasi Manajemen',              '978-602-038-102-1',2021, 5, 4,'Rak C-01');

INSERT INTO buku_pengarang (id_buku, id_pengarang) VALUES
(1,1),(2,1),(2,2),(3,2),(4,3),(5,5),(6,5),(6,3),(7,6),(8,6),(9,4),(10,4);

INSERT INTO peminjaman (nim, id_petugas, tanggal_peminjaman, tanggal_jatuh_tempo, status, kode_transaksi, tanggal_kembali, denda) VALUES
('2211101234',1,'2026-09-05','2026-09-12','Kembali', 'TR-2026-001','2026-09-14',4000),
('2211101235',2,'2026-09-10','2026-09-17','Kembali', 'TR-2026-002','2026-09-16',0),
('2211202101',1,'2026-09-20','2026-09-27','Kembali', 'TR-2026-003','2026-10-01',12000),
('2211303015',3,'2026-10-01','2026-10-08','Kembali', 'TR-2026-004','2026-10-08',0),
('2311101002',2,'2026-10-10','2026-10-17','Kembali', 'TR-2026-005','2026-10-19',4000),
('2211101234',1,'2026-10-15','2026-10-22','Kembali', 'TR-2026-006','2026-10-21',0),
('2311102007',4,'2026-10-25','2026-11-01','Dipinjam','TR-2026-007',NULL,0),
('2211303015',5,'2026-10-28','2026-11-04','Dipinjam','TR-2026-008',NULL,0);

INSERT INTO detail_peminjaman (id_peminjaman, id_buku, tanggal_pengembalian_aktual, jumlah_denda) VALUES
(1,1,'2026-09-14',2000),(1,7,'2026-09-14',2000),
(2,1,'2026-09-16',0),
(3,2,'2026-10-01',4000),(3,7,'2026-10-01',4000),(3,9,'2026-10-01',4000),
(4,4,'2026-10-07',0),(4,8,'2026-10-08',0),
(5,1,'2026-10-19',2000),(5,10,'2026-10-19',2000),
(6,6,'2026-10-21',0),
(7,3,NULL,0),(7,7,NULL,0),
(8,9,NULL,0),(8,10,NULL,0);

-- =====================================================================
-- 6. AKUN & ALUR DEMO
--    Petugas   : rina.w / admin123
--    Mahasiswa : 2311102007 / mhs123  (juga: 2211101234, 2211101235, dst.)
--    Sesi login per peran disimpan terpisah, jadi petugas dan mahasiswa
--    bisa login bersamaan di satu browser.
-- =====================================================================

CREATE INDEX IF NOT EXISTS idx_peminjaman_nim       ON peminjaman(nim);
CREATE INDEX IF NOT EXISTS idx_detail_peminjaman    ON detail_peminjaman(id_peminjaman);
CREATE INDEX IF NOT EXISTS idx_akses_loker_nim      ON akses_loker(nim);
CREATE INDEX IF NOT EXISTS idx_akses_loker_waktu    ON akses_loker(waktu_akses DESC);

-- ---------------------------------------------------------------------
-- reset_demo_data(): kembalikan transaksi, stok, dan loker ke kondisi
-- awal tanpa menghapus data master. Jalankan sebelum presentasi:
--     SELECT reset_demo_data();
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION reset_demo_data()
RETURNS void
LANGUAGE plpgsql
AS $$
BEGIN
    TRUNCATE akses_loker, detail_peminjaman, peminjaman RESTART IDENTITY CASCADE;

    UPDATE loker
       SET is_occupied = FALSE,
           nim = NULL,
           updated_at = NOW();

    UPDATE buku SET stok_tersedia = jumlah_stok;

    INSERT INTO peminjaman
        (id_peminjaman, nim, id_petugas, tanggal_peminjaman, tanggal_jatuh_tempo,
         status, kode_transaksi, tanggal_kembali, denda)
    VALUES
        (1,'2211101234',1,'2026-09-05','2026-09-12','Kembali', 'TR-2026-001','2026-09-14',4000),
        (2,'2211101235',2,'2026-09-10','2026-09-17','Kembali', 'TR-2026-002','2026-09-16',0),
        (3,'2211202101',1,'2026-09-20','2026-09-27','Kembali', 'TR-2026-003','2026-10-01',12000),
        (4,'2211303015',3,'2026-10-01','2026-10-08','Kembali', 'TR-2026-004','2026-10-08',0),
        (5,'2311101002',2,'2026-10-10','2026-10-17','Kembali', 'TR-2026-005','2026-10-19',4000),
        (6,'2211101234',1,'2026-10-15','2026-10-22','Kembali', 'TR-2026-006','2026-10-21',0),
        (7,'2311102007',4,'2026-10-25','2026-11-01','Dipinjam','TR-2026-007',NULL,0),
        (8,'2211303015',5,'2026-10-28','2026-11-04','Dipinjam','TR-2026-008',NULL,0);

    INSERT INTO detail_peminjaman
        (id_peminjaman, id_buku, tanggal_pengembalian_aktual, jumlah_denda)
    VALUES
        (1,1,'2026-09-14',2000),(1,7,'2026-09-14',2000),
        (2,1,'2026-09-16',0),
        (3,2,'2026-10-01',4000),(3,7,'2026-10-01',4000),(3,9,'2026-10-01',4000),
        (4,4,'2026-10-07',0),(4,8,'2026-10-08',0),
        (5,1,'2026-10-19',2000),(5,10,'2026-10-19',2000),
        (6,6,'2026-10-21',0),
        (7,3,NULL,0),(7,7,NULL,0),
        (8,9,NULL,0),(8,10,NULL,0);

    PERFORM setval(pg_get_serial_sequence('peminjaman', 'id_peminjaman'), 8, true);
    PERFORM setval(pg_get_serial_sequence('detail_peminjaman', 'id_detail'), 15, true);

    -- Buku yang masih dipinjam pada data awal: 3, 7, 9, 10.
    UPDATE buku SET stok_tersedia = jumlah_stok - 1 WHERE id_buku IN (3, 7, 9, 10);
END;
$$;
