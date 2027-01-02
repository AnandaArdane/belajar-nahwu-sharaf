# Pilihan latihan

Menu Latihan membuka "Mau latihan apa?", untuk berlatih di luar sesi.

| Berkas | Isi |
| --- | --- |
| `data/materi/latihan.json` | Semua pilihan, tahapnya, dan isi kartunya. Ditulis tangan |
| `lib/data/pilihan_latihan.dart` | `PilihanLatihan`: bahannya, dan yang dikerjakan berikutnya |
| `lib/layar/pilih_latihan.dart` | `LayarPilihLatihan` |

- **Bahannya dari pelajaran.** Setiap pilihan mengumpulkan latihan sejenis dari semua sesi di jalur. Tidak ada soal yang ditulis khusus untuk layar ini.
- **Terbuka** begitu semua cek paham di salah satu sesi yang memuatnya lulus. Soal dari sesi yang belum lulus tidak pernah muncul.
- **Satu kali ketuk, satu latihan.** Yang dibuka adalah yang paling lama tidak dilatih, di dalam atau di luar sesinya, jadi semuanya bergiliran.
- **Hasilnya** dicatat dengan `Kemajuan.catatLatihanBebas`: harinya terhitung belajar, dan yang keliru masuk [jadwal ulang](jadwal-ulang.md). Sesinya tidak ikut tercatat selesai.
- **Yang terbuka** berurutan seperti di datanya: kotak dua kolom, lalu kartu lebar. Kalau kotaknya ganjil, kotak terakhir menjadi kartu lebar.
- **Yang terkunci** diurutkan menurut tahapnya, dan bagiannya hilang kalau semua sudah terbuka.

## Menambah pilihan

| Bidang | Isi |
| --- | --- |
| `jenis` | Sama dengan `jenis` di latihan pelajaran. Boleh tidak ada selama jenisnya belum dibuat |
| `cari` | Hanya untuk `buru`: `isim`, `fiil`, atau `huruf`, menurut `berarti` dari syaratnya |
| `tahap` | Tahap pertama yang memuatnya |
| `judul`, `isi` | Tulisannya |
| `kartu` | `gaya` dan daftar `kata`. Wajib begitu ada pelajaran yang memakainya |

| `gaya` | Gambar di kartunya | `kata` |
| --- | --- | --- |
| `tanda` | Kata dengan bagian berwarna | 1, dengan `tandai` |
| `isim`, `fiil`, `huruf` | Kata di dalam ayat, yang diburu berlatar warna dan bentuk jenisnya | 1, dengan `tandai` |
| `bentuk` | Kata di panel terang dengan bagian berwarna | 1, dengan `tandai` |
| `jenis` | Bentuk isim, fi'il, dan huruf | Kosong |
| `pasangan` | Dua kata di ubinnya masing-masing | 2 |
| `harakat` | Kata, lalu bagian yang ditandai di dalam lingkaran | 1, dengan `tandai` |
| `akar` | Tiga huruf akar tanpa harakat. Selalu lebar | 1, `tandai` menunjuk huruf akarnya |
| `kata` | Satu kata. Selalu lebar | 1 |

Gaya baru didaftarkan di `GayaPilihan`, digambar di `_Contoh`, dan ditambahkan ke `GAYA` di `alat/pelajaran/periksa.mjs`.

Pemeriksa di `alat/pelajaran` menolak latihan pelajaran yang tidak masuk tepat satu pilihan. Jenis `arti-ayat` dan `bedah` dikecualikan, karena tidak ada di desain layar ini.

Latihan Kembar beda sudah ada, dan terbuka begitu ada pelajaran yang memakainya. Latihan Kenapa harakatnya pertama dipakai di 5.3, jadi `tahap`-nya 5, bukan 6 seperti di desain. Selama keduanya masih terkunci, barisnya berada di atas Kembar beda.
