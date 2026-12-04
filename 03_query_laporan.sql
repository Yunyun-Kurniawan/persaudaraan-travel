-- Laporan: jadwal + kapasitas + kursi terisi AKTIF + sisa kursi
SELECT j.id_jadwal, a.nama_armada, a.kapasitas_kursi, j.tanggal, j.jam_berangkat,
 j.lokasi_asal, j.lokasi_tujuan, j.tarif_simulasi,
 COUNT(r.id_reservasi) FILTER (WHERE r.status_reservasi='AKTIF') AS kursi_terisi_aktif,
 a.kapasitas_kursi - COUNT(r.id_reservasi) FILTER (WHERE r.status_reservasi='AKTIF') AS sisa_kursi
FROM jadwal j JOIN armada a ON a.id_armada=j.id_armada
LEFT JOIN reservasi r ON r.id_jadwal=j.id_jadwal
GROUP BY j.id_jadwal, a.nama_armada, a.kapasitas_kursi, j.tanggal, j.jam_berangkat, j.lokasi_asal, j.lokasi_tujuan, j.tarif_simulasi
ORDER BY j.tanggal, j.jam_berangkat;
-- Kursi AKTIF per jadwal
SELECT id_jadwal, nomor_kursi, kode_booking FROM reservasi WHERE status_reservasi='AKTIF' ORDER BY id_jadwal, nomor_kursi;
