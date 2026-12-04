
import os, random, string
from flask import Flask, render_template, request, redirect, url_for, flash
import psycopg2, psycopg2.extras
from dotenv import load_dotenv
load_dotenv()
app = Flask(__name__, template_folder='.', static_folder='.')
app.secret_key = os.getenv("SECRET_KEY","persaudaraan-dev-key")
def conn():
    url = os.getenv("DATABASE_URL")
    if not url: raise RuntimeError("DATABASE_URL belum diatur di .env")
    return psycopg2.connect(url, sslmode="require")
def kode_booking():
    return "PTA-" + "".join(random.choices(string.ascii_uppercase+string.digits, k=6))
@app.route("/")
def index():
    with conn() as c:
        with c.cursor(cursor_factory=psycopg2.extras.RealDictCursor) as cur:
            cur.execute(open("sql/03_query_laporan.sql").read().split("-- Kursi")[0])
            jadwal = cur.fetchall()
    return render_template("index.html", jadwal=jadwal)
@app.route("/pesan/<int:id_jadwal>", methods=["GET","POST"])
def pesan(id_jadwal):
    with conn() as c:
        with c.cursor(cursor_factory=psycopg2.extras.RealDictCursor) as cur:
            cur.execute("SELECT j.*, a.nama_armada, a.kapasitas_kursi FROM jadwal j JOIN armada a ON a.id_armada=j.id_armada WHERE j.id_jadwal=%s",(id_jadwal,))
            j = cur.fetchone()
            if not j: flash("Jadwal tidak ditemukan."); return redirect(url_for("index"))
            cur.execute("SELECT nomor_kursi FROM reservasi WHERE id_jadwal=%s AND status_reservasi='AKTIF'",(id_jadwal,))
            terisi = {r["nomor_kursi"] for r in cur.fetchall()}
            if request.method=="POST":
                nama=request.form.get("nama","").strip(); telp=request.form.get("telepon","").strip()
                try: kursi=int(request.form.get("kursi","0"))
                except: kursi=0
                if not nama or not telp: flash("Nama dan nomor telepon wajib diisi."); return redirect(request.url)
                if kursi<1 or kursi>j["kapasitas_kursi"]: flash("Nomor kursi di luar kapasitas armada."); return redirect(request.url)
                if kursi in terisi: flash("Kursi sudah dipesan (AKTIF). Pilih kursi lain."); return redirect(request.url)
                kb=kode_booking()
                try:
                    cur.execute("INSERT INTO reservasi(id_jadwal,kode_booking,nama_penumpang,nomor_telepon_simulasi,nomor_kursi,status_reservasi) VALUES(%s,%s,%s,%s,%s,'AKTIF')",(id_jadwal,kb,nama,telp,kursi))
                    c.commit()
                except Exception as e:
                    c.rollback(); flash("Gagal menyimpan. Kursi mungkin baru saja dipesan orang lain."); return redirect(request.url)
                return render_template("sukses.html", kode=kb, nama=nama, kursi=kursi, jadwal=j)
            return render_template("pesan.html", jadwal=j, terisi=sorted(terisi))
@app.route("/cek", methods=["GET","POST"])
def cek():
    hasil=None
    if request.method=="POST":
        kode=request.form.get("kode","").strip().upper(); telp=request.form.get("telepon","").strip()
        with conn() as c:
            with c.cursor(cursor_factory=psycopg2.extras.RealDictCursor) as cur:
                cur.execute("SELECT r.*, j.tanggal, j.jam_berangkat, j.lokasi_asal, j.lokasi_tujuan, j.tarif_simulasi, a.nama_armada FROM reservasi r JOIN jadwal j ON j.id_jadwal=r.id_jadwal JOIN armada a ON a.id_armada=j.id_armada WHERE r.kode_booking=%s AND r.nomor_telepon_simulasi=%s",(kode,telp))
                hasil=cur.fetchone()
                if not hasil: flash("Reservasi tidak ditemukan. Periksa kode booking + nomor telepon.")
    return render_template("cek.html", hasil=hasil)
@app.route("/batalkan/<kode>", methods=["POST"])
def batalkan(kode):
    with conn() as c:
        with c.cursor() as cur:
            cur.execute("UPDATE reservasi SET status_reservasi='DIBATALKAN' WHERE kode_booking=%s AND status_reservasi='AKTIF'",(kode,))
            c.commit(); flash("Reservasi dibatalkan. Kursi kembali tersedia." if cur.rowcount else "Reservasi sudah dibatalkan / tidak ditemukan.")
    return redirect(url_for("cek"))
@app.errorhandler(Exception)
def err(e):
    # Jangan tampilkan password / connection string saat error
    return render_template("error.html", pesan="Terjadi kesalahan. Coba lagi dan periksa koneksi database."), 500
if __name__=="__main__": app.run(debug=True)
