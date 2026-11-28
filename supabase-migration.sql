-- Run this once in the Supabase SQL Editor for an existing project.

ALTER TABLE mahasiswa ADD COLUMN IF NOT EXISTS telepon VARCHAR(30);
ALTER TABLE mahasiswa ADD COLUMN IF NOT EXISTS alamat TEXT;
ALTER TABLE mahasiswa ADD COLUMN IF NOT EXISTS pin_loker VARCHAR(6);

ALTER TABLE peminjaman
    ADD COLUMN IF NOT EXISTS jumlah_perpanjangan INT NOT NULL DEFAULT 0;

SELECT setval(pg_get_serial_sequence('buku', 'id_buku'), COALESCE(MAX(id_buku), 1), COUNT(*) > 0) FROM buku;

CREATE TABLE IF NOT EXISTS loker (
    id_loker VARCHAR(10) PRIMARY KEY,
    is_occupied BOOLEAN NOT NULL DEFAULT FALSE,
    nim_mahasiswa VARCHAR(20) REFERENCES mahasiswa(nim) ON DELETE SET NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS akses_loker (
    id_akses BIGSERIAL PRIMARY KEY,
    nim_mahasiswa VARCHAR(20) REFERENCES mahasiswa(nim) ON DELETE SET NULL,
    id_loker VARCHAR(10) REFERENCES loker(id_loker) ON DELETE SET NULL,
    waktu_akses TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    status_akses VARCHAR(30) NOT NULL
);

INSERT INTO loker (id_loker)
SELECT 'L-' || LPAD(slot::TEXT, 2, '0')
FROM GENERATE_SERIES(1, 80) AS slots(slot)
ON CONFLICT (id_loker) DO NOTHING;