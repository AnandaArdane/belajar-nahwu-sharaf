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
- **Yang terkunci** diurutkan menurut tahapnya.

## Menambah pilihan

| Bidang | Isi |
| --- | --- |
| `jenis` | Sama dengan `jenis` di latihan pelajaran. Boleh tidak ada selama jenisnya belum dibuat |
| `cari` | Hanya untuk `buru`: `isim`, `fiil`, atau `huruf`, menurut `berarti` dari syaratnya |
| `tahap` | Tahap pertama yang memuatnya |
| `judul`, `isi` | Tulisannya |
| `kartu` | `gaya` (`biru`, `kuning`, atau `ungu`) dan `kata`. Wajib begitu ada pelajaran yang memakainya |

Pemeriksa di `alat/pelajaran` menolak latihan pelajaran yang tidak masuk tepat satu pilihan. Jenis `arti-ayat` dikecualikan, karena tidak ada di desain layar ini.

Desain baru punya kartu untuk tiga pilihan pertama. Kartu untuk pilihan lain didesain dulu sebelum pelajaran yang memakainya ditambah.
