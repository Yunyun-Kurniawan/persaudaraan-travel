-- PT Persaudaraan Travel & Adventure | Reservasi Travel Bandung-Pangandaran
-- Neon PostgreSQL - jalankan di Neon SQL Editor
CREATE TABLE IF NOT EXISTS armada (
  id_armada SERIAL PRIMARY KEY,
  nama_armada VARCHAR(100) NOT NULL,
  jenis_kendaraan VARCHAR(50) NOT NULL,
  kapasitas_kursi INT NOT NULL CHECK (kapasitas_kursi > 0),
  plat_nomor_simulasi VARCHAR(20) UNIQUE NOT NULL,
  status_armada VARCHAR(20) NOT NULL DEFAULT 'AKTIF' CHECK (status_armada IN ('AKTIF','PERAWATAN','NONAKTIF'))
);
CREATE TABLE IF NOT EXISTS jadwal (
  id_jadwal SERIAL PRIMARY KEY,
  id_armada INT NOT NULL REFERENCES armada(id_armada) ON DELETE RESTRICT,
  tanggal DATE NOT NULL,
  jam_berangkat TIME NOT NULL,
  lokasi_asal VARCHAR(100) NOT NULL DEFAULT 'Bandung',
  lokasi_tujuan VARCHAR(100) NOT NULL DEFAULT 'Pangandaran',
  tarif_simulasi NUMERIC(12,2) NOT NULL CHECK (tarif_simulasi >= 0),
  UNIQUE(id_armada, tanggal, jam_berangkat)
);
CREATE TABLE IF NOT EXISTS reservasi (
  id_reservasi SERIAL PRIMARY KEY,
  id_jadwal INT NOT NULL REFERENCES jadwal(id_jadwal) ON DELETE RESTRICT,
  kode_booking VARCHAR(20) UNIQUE NOT NULL,
  nama_penumpang VARCHAR(100) NOT NULL,
  nomor_telepon_simulasi VARCHAR(20) NOT NULL,
  nomor_kursi INT NOT NULL CHECK (nomor_kursi >= 1),
  status_reservasi VARCHAR(20) NOT NULL DEFAULT 'AKTIF' CHECK (status_reservasi IN ('AKTIF','DIBATALKAN')),
  dibuat_pada TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
-- Aturan bisnis: satu kursi AKTIF hanya boleh ada satu kali per jadwal (cegah double booking)
CREATE UNIQUE INDEX IF NOT EXISTS ux_reservasi_aktif ON reservasi(id_jadwal, nomor_kursi) WHERE status_reservasi='AKTIF';
