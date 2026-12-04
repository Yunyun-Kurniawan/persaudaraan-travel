# PT Persaudaraan Travel & Adventure — Reservasi Travel Bandung–Pangandaran
Komputasi Awan (SIF61127) — Tugas 10 / Praktik-4
## Cara menjalankan
1. Buat proyek Neon Free, jalankan `sql/01_schema.sql` lalu `sql/02_data_simulasi.sql` di Neon SQL Editor.
2. Salin `.env.example` menjadi `.env`, isi `DATABASE_URL` dari menu Connect di Neon (jangan bagikan).
3. `python -m venv .venv` → aktifkan → `pip install -r requirements.txt` → `python app.py`
4. Buka http://127.0.0.1:5000 — Lihat jadwal → Pesan → Cek Reservasi (kode + telepon) → Batalkan.
## Aturan bisnis
Satu jadwal = satu armada. Satu kursi AKTIF hanya boleh satu reservasi per jadwal (unique index parsial). Pembatalan mengubah status di Neon, bukan hanya di browser, sehingga kursi kembali tersedia. Semua data simulasi.
