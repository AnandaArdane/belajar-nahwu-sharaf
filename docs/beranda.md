# Beranda dan jalur belajar

| Berkas | Isi |
| --- | --- |
| `data/materi/jalur.json` | Tahap, sesi, dan pelajarannya, berurutan. Ditulis tangan |
| `data/materi/menyala.json` | Pelajaran yang menyalakan setiap kata surah, keterangan katanya, dan arti ayatnya. Disusun `alat/menyala`, jangan diedit |
| `lib/data/jalur.dart` | `Jalur`: sesi yang sekarang, dan keadaan setiap sesi |
| `lib/data/menyala.dart` | `SurahMenyala` dan `AyatMenyala`: kata yang menyala menurut kemajuan |
| `lib/layar/utama.dart` | Menu bawah. Halaman baru didaftarkan di sini |
| `lib/layar/beranda.dart` | `LayarBeranda` menghitung isinya, `TampilanBeranda` menggambarnya |
| `lib/layar/jalur.dart` | `LayarJalur` |
| `lib/layar/ayat.dart` | `LayarAyat`, bagian Ayat |
| `lib/komponen/lembar_libur.dart` | Lembar untuk mengganti hari libur |

## Sesi yang terbuka

- Sesi terbuka setelah semua cek paham sebelumnya lulus. Latihannya boleh belum selesai.
- "Hari ini" adalah sesi pertama yang belum selesai, termasuk latihannya. Sesi yang sama dibuka tombol di Beranda.
- Sesi yang berkas pelajarannya belum lengkap ditulis "Segera" dan tidak menghalangi sesi sesudahnya. Tulisan ini tidak ada di desain, dan hilang sendiri setelah berkasnya ditambah.
- Penutup tahap adalah baris terakhir di tahapnya, dari `data/penutup/`. Baris ini tidak ada di papan Jalur, dan memakai tampilan baris sesi. Penutup terbuka setelah semua cek paham tahapnya lulus, dan tahap berikutnya terbuka setelah penutupnya selesai. Selama ada pelajaran di tahapnya yang belum tersedia, penutupnya “Segera” dan tidak menghalangi.
- Tahap 8 sampai 11 belum masuk `jalur.json`, mengikuti isi versi pertama di `docs/keputusan.md`.

## Bagian "Ulang"

- Letaknya setelah Latihan, mengikuti desain. Isinya banyaknya yang jatuh tempo, atau kapan ulangan berikutnya. Bagian ini belum ada selama tidak ada yang dijadwalkan.
- Mengetuk bagian Ulang membuka [ulangan harian](jadwal-ulang.md#layar-ulang) kapan saja.
- Setelah latihan hari ini selesai, sesinya tetap tampil dan tombolnya menjadi "Mulai ulangan" sampai tidak ada yang jatuh tempo. Sesi berikutnya tetap bisa dibuka dari Jalur.

## Kata yang menyala

Satu kata menyala setelah pelajaran paling awal yang memenuhi salah satu dari ini lulus:

| `dasar` | Artinya |
| --- | --- |
| `arti` | Arti semua bagian katanya sudah diajarkan di kosakata. ال tidak dihitung |
| `tanda` | Jenis katanya bisa dikenali dari syarat yang sudah diajarkan, misalnya ال di 2.2 atau fi'il di 3.1 |
| `contoh` | Kata di ayat itu menjadi contoh pelajarannya di kurikulum |
| `pilah` | Tidak ada yang cocok, jadi menunggu 4.11, "Memilah setiap kata" |

Semuanya dihitung dari data, jadi tidak ada kata yang dinyalakan satu per satu. Setelah kosakata, syarat, atau kurikulum berubah, jalankan `npm run susun` di `alat/menyala`. Pemeriksaannya gagal kalau berkasnya tertinggal.

Surah lain ditambah di `SURAH` di `alat/menyala/susun.mjs`. Surah berikutnya tampil setelah semua kata sebelumnya menyala.

## Bagian "Ayat"

Satu ayat dibaca setelah latihan terakhir, sebelum "Sesi selesai", tanpa soal. Bagian ini juga bisa dibuka langsung dari Beranda.

- **Ayatnya** yang paling banyak katanya dinyalakan sesi itu. Kalau sama banyak, yang terakhir. Sesi yang tidak menyalakan kata mendapat ayat yang sudah punya kata menyala, bergantian menurut urutan sesinya.
- **Tidak ada** selama belum ada kata yang menyala, misalnya di 1.1 dan 1.2, dan di penutup tahap, karena hasil penutup sudah menampilkan ayat dan artinya.
- **Kata menyala** yang diketuk menampilkan `isi` dan judul pelajarannya. Isinya arti dari kosakata, atau jenis katanya. Jenis yang belum diajarkan di pelajaran itu tidak disebut.
- **Kata redup** yang diketuk menampilkan tahap yang mengajarkannya.
- **Arti ayat** disalin `alat/menyala` dari `data/arti/arti-ayat.json` tanpa nomor catatan kaki, supaya aplikasi tidak perlu memuat arti 6.236 ayat. Sumbernya disebut di layar Sumber data.

## Hari libur

- Satu hari atau tanpa hari libur, bawaannya Jumat. Disimpan di [kemajuan](kemajuan.md).
- Perubahan berlaku mulai hari ini. Hari yang sudah lewat tetap memakai hari libur yang lama.
- Belajar di hari libur tetap dicatat. Kalau hari ini libur dan belum belajar, yang tampil kotak liburnya, mengikuti desain.

## Yang belum ada

- Lama sesi adalah perkiraan dari jumlah langkah dan soal, lihat `Sesi.menit`.
