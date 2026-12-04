-- Data simulasi (fiktif, bukan jadwal/harga sungguhan)
INSERT INTO armada (nama_armada, jenis_kendaraan, kapasitas_kursi, plat_nomor_simulasi) VALUES
('Persaudaraan 01','Elf Long',12,'D 1001 PTA'),
('Persaudaraan 02','Hiace',10,'D 1002 PTA'),
('Persaudaraan 03','Elf Short',10,'D 1003 PTA'),
('Persaudaraan 04','Hiace Premio',8,'D 1004 PTA')
ON CONFLICT (plat_nomor_simulasi) DO NOTHING;
INSERT INTO jadwal (id_armada, tanggal, jam_berangkat, lokasi_asal, lokasi_tujuan, tarif_simulasi) VALUES
(1,'2026-12-07','07:00','Bandung','Pangandaran',125000),
(1,'2026-12-07','14:00','Bandung','Pangandaran',125000),
(2,'2026-12-08','07:00','Bandung','Pangandaran',135000),
(2,'2026-12-08','14:00','Bandung','Pangandaran',135000),
(3,'2026-12-09','07:00','Bandung','Pangandaran',120000),
(4,'2026-12-09','14:00','Bandung','Pangandaran',140000)
ON CONFLICT DO NOTHING;
-- Contoh reservasi: 1 AKTIF, 1 DIBATALKAN (kursi yang dibatalkan bisa dipesan lagi)
INSERT INTO reservasi (id_jadwal, kode_booking, nama_penumpang, nomor_telepon_simulasi, nomor_kursi, status_reservasi) VALUES
(1,'PTA-7K2M9Q','Andi Simulasi','081200000001',1,'AKTIF'),
(1,'PTA-3B8X1Z','Budi Simulasi','081200000002',2,'DIBATALKAN')
ON CONFLICT (kode_booking) DO NOTHING;
