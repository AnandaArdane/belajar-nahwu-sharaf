# Sesi belajar

Satu sesi adalah satu pelajaran atau lebih yang dikerjakan sekali jalan, lalu ditutup latihannya. Urutannya halaman awal, penjelasan, dan cek paham setiap pelajaran, ringkasan kalau ada, latihan, [satu ayat](beranda.md#bagian-ayat), lalu hasilnya.

| Berkas | Isi |
| --- | --- |
| `data/materi/jalur.json` | Pelajaran yang menjadi satu sesi, lihat [Beranda dan jalur](beranda.md) |
| `lib/data/sesi.dart` | `Sesi` |
| `lib/layar/sesi.dart` | `LayarSesi` menjalankan bagiannya satu per satu dan mencatat kemajuannya |
| `lib/layar/pembuka.dart` | `LayarPembuka`, halaman awal setiap pelajaran |
| `lib/data/posisi.dart` | `Posisi`: letak pelajaran di tahapnya, beserta pelajaran sebelum dan sesudahnya |
| `lib/layar/ringkasan.dart` | `LayarRingkasan`, dari bidang `ringkasan` |
| `lib/layar/selesai.dart` | `LayarSelesai`, kata yang baru menyala |
| `lib/layar/tahap_selesai.dart` | `LayarTahapSelesai`, hasil penutup tahap |
| `lib/layar/beranda.dart` | `LayarBeranda` membuka sesi pertama yang belum selesai |

- **Pengelompokan dari data.** `jalur.json` menyebut pelajaran setiap sesi, misalnya 2.2 dan 2.3 menjadi satu sesi lima bagian seperti di desain. Latihannya ditulis di pelajaran terakhir. Sesi bisa dibuka setelah semua berkas pelajarannya ada.
- **Tombol setelah lulus** bertuliskan "Lanjut ke tanwin" kalau pelajaran sesudahnya punya `sebutan`. Selain itu "Lanjut", "Lihat ringkasan", atau "Mulai latihan".
- **Melanjutkan.** Sesi dibuka di bagian pertama yang belum selesai menurut [kemajuan](kemajuan.md). Latihan yang ditinggal di tengah jalan dimulai lagi dari ringkasan.
- **Penutup tahap** (`Penutup` di `lib/data/sesi.dart`) adalah sesi tanpa pelajaran: langsung latihan, lalu `LayarTahapSelesai`. Tombolnya membuka jalur belajar, tempat tahap berikutnya ditulis "Terbuka besok". Tesnya di `test/penutup_test.dart`.
- **Setelah hasilnya** ada dua tombol: "Selesai" ke Beranda, dan "Latihan lagi" ke [putaran latihan](putaran-latihan.md), atau "Mulai ulangan" kalau ada yang jatuh tempo.
- **Keluar.** Tombol silang dan tombol kembali Android menuju halaman yang membuka sesinya. Setelah selesai, tujuannya selalu Beranda.

## Halaman awal pelajaran

- Kata besarnya kata pertama di `langkah`. `tujuan` dan `inti` berasal dari berkas pelajaran, tahapnya dari `jalur.json`, dan judul pelajaran sebelum dan sesudahnya dari `kurikulum/kurikulum.json`.
- "Sudah dipelajari" dan "Bekal untuk pelajaran ini sudah lengkap" hanya tampil kalau pelajaran sebelumnya sudah lulus dan berkasnya ada.
- Ruas di atas berwarna kuning untuk pelajaran yang sudah lulus, bukan untuk semua yang letaknya lebih awal.
- Halaman ini tidak masuk hitungan bagian. Penjelasan pertama tetap bagian 1 dari 5.
- Kartu fi'il dan huruf belum digambar di desain. Katanya di atas panel terang, mengikuti aturan warna di pola layar.

`test/pembuka_test.dart` membandingkan tiga papan desainnya.

Sesi yang diulang tidak menyalakan kata baru, jadi judul hasilnya "Sesi hari ini selesai". Bagian "Diulang besok" berisi semua yang dijadwalkan besok: soal yang keliru menurut yang dilatih, misalnya "Tanda ال", lalu kosakatanya di satu baris. Bagian ini tidak tampil kalau besok tidak ada ulangan.

`test/sesi_test.dart` memainkan 2.2 dan 2.3 dari Beranda sampai selesai, dan mencocokkan setiap layar yang belum dijawab dengan papan desainnya.

`test/tahap_1_test.dart` memainkan seluruh Tahap 1 seperti penguji: dari aplikasi yang baru dipasang, satu sesi, ulangannya, dan satu putaran latihan setiap hari, sampai penutupnya.
