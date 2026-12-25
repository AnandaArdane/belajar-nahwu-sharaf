# Sesi belajar

Satu sesi adalah satu pelajaran atau lebih yang dikerjakan sekali jalan, lalu ditutup latihannya. Urutannya penjelasan dan cek paham setiap pelajaran, ringkasan kalau ada, latihan, lalu hasilnya.

| Berkas | Isi |
| --- | --- |
| `data/materi/jalur.json` | Pelajaran yang menjadi satu sesi, lihat [Beranda dan jalur](beranda.md) |
| `lib/data/sesi.dart` | `Sesi` |
| `lib/layar/sesi.dart` | `LayarSesi` menjalankan bagiannya satu per satu dan mencatat kemajuannya |
| `lib/layar/ringkasan.dart` | `LayarRingkasan`, dari bidang `ringkasan` |
| `lib/layar/selesai.dart` | `LayarSelesai`, kata yang baru menyala |
| `lib/layar/tahap_selesai.dart` | `LayarTahapSelesai`, hasil penutup tahap |
| `lib/layar/beranda.dart` | `LayarBeranda` membuka sesi pertama yang belum selesai |

- **Pengelompokan dari data.** `jalur.json` menyebut pelajaran setiap sesi, misalnya 2.2 dan 2.3 menjadi satu sesi lima bagian seperti di desain. Latihannya ditulis di pelajaran terakhir. Sesi bisa dibuka setelah semua berkas pelajarannya ada.
- **Tombol setelah lulus** bertuliskan "Lanjut ke tanwin" kalau pelajaran sesudahnya punya `sebutan`. Selain itu "Lanjut", "Lihat ringkasan", atau "Mulai latihan".
- **Melanjutkan.** Sesi dibuka di bagian pertama yang belum selesai menurut [kemajuan](kemajuan.md). Latihan yang ditinggal di tengah jalan dimulai lagi dari ringkasan.
- **Penutup tahap** (`Penutup` di `lib/data/sesi.dart`) adalah sesi tanpa pelajaran: langsung latihan, lalu `LayarTahapSelesai`. Tombolnya membuka jalur belajar, tempat tahap berikutnya sudah terbuka. Tesnya di `test/penutup_test.dart`.
- **Keluar.** Tombol silang dan tombol kembali Android menuju halaman yang membuka sesinya. Setelah selesai, tujuannya selalu Beranda.

Sesi yang diulang tidak menyalakan kata baru, jadi judul hasilnya "Sesi hari ini selesai". Bagian "Diulang besok" tampil kalau `LayarSelesai.ulang` diisi, menunggu hitungan jadwal ulang (C13).

`test/sesi_test.dart` memainkan 2.2 dan 2.3 dari Beranda sampai selesai, dan mencocokkan setiap layar yang belum dijawab dengan papan desainnya.
