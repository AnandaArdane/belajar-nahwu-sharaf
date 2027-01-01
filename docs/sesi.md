# Sesi belajar

Satu sesi adalah satu pelajaran atau lebih yang dikerjakan sekali jalan, lalu ditutup latihannya. Urutannya halaman awal, teori, penjelasan, dan cek paham setiap pelajaran, ringkasan kalau ada, latihan, [satu ayat](beranda.md#bagian-ayat), lalu hasilnya.

| Berkas | Isi |
| --- | --- |
| `data/materi/jalur.json` | Pelajaran yang menjadi satu sesi, lihat [Beranda dan jalur](beranda.md) |
| `lib/data/sesi.dart` | `Sesi` |
| `lib/layar/sesi.dart` | `LayarSesi` menjalankan bagiannya satu per satu dan mencatat kemajuannya |
| `lib/layar/judul_pelajaran.dart` | `LayarJudul`, halaman judul besar dengan tombol Masuk |
| `lib/layar/pengantar.dart` | `LayarPengantar`, penjelasan singkat sebelum penjelasan pertama |
| `lib/layar/teori.dart` | `LayarTeori`, halaman dari bidang `teori` |
| `lib/layar/uraian.dart` | `IsiUraian`, penjelasan panjang dari `teori.uraian` |
| `lib/layar/coba_sendiri.dart` | `LayarCoba`, halaman terakhirnya |
| `lib/data/posisi.dart` | `Posisi`: letak pelajaran di tahapnya, beserta pelajaran sebelum dan sesudahnya |
| `lib/layar/ringkasan.dart` | `LayarRingkasan`, dari bidang `ringkasan` |
| `lib/layar/selesai.dart` | `LayarSelesai`, kata yang baru menyala |
| `lib/layar/tahap_selesai.dart` | `LayarTahapSelesai`, hasil penutup tahap |
| `lib/layar/beranda.dart` | `LayarBeranda` membuka sesi pertama yang belum selesai |

- **Pengelompokan dari data.** `jalur.json` menyebut pelajaran setiap sesi, misalnya 2.2 dan 2.3 menjadi satu sesi lima bagian seperti di desain. Latihannya ditulis di pelajaran terakhir. Sesi bisa dibuka setelah semua berkas pelajarannya ada.
- **Tombol setelah lulus** bertuliskan "Lanjut ke tanwin" kalau pelajaran sesudahnya punya `sebutan`. Selain itu "Lanjut", "Lihat ringkasan", atau "Mulai latihan".
- **Melanjutkan.** Sesi dibuka di bagian pertama yang belum selesai menurut [kemajuan](kemajuan.md). Latihan yang ditinggal di tengah jalan dimulai lagi dari ringkasan. Di [versi development](rilis-apk.md#versi-development), sesi itu dibuka dari halaman judulnya.
- **Penutup tahap** (`Penutup` di `lib/data/sesi.dart`) adalah sesi tanpa pelajaran: langsung latihan, lalu `LayarTahapSelesai`. Tombolnya membuka jalur belajar, tempat tahap berikutnya ditulis "Terbuka besok". Tesnya di `test/penutup_test.dart`.
- **Setelah hasilnya** ada dua tombol: "Selesai" ke Beranda, dan "Latihan lagi" ke [putaran latihan](putaran-latihan.md), atau "Mulai ulangan" kalau ada yang jatuh tempo.
- **Keluar.** Tombol silang dan tombol kembali Android menuju halaman yang membuka sesinya. Setelah selesai, tujuannya selalu Beranda.

## Halaman awal pelajaran

Setiap pelajaran diawali dua halaman: judul besar dengan tombol Masuk, lalu penjelasan singkat dengan tombol Mulai belajar. Setelah itu teori, baru penjelasan pertama. Tombol tutup di keduanya kembali ke Beranda.

- Latar halaman judul kuning untuk pelajaran `netral`, dengan tombol ungu. Pelajaran `isim` memakai latar biru dengan tombol kuning, `fiil` latar jingga dan `huruf` latar hijau dengan tombol ungu. Dipilih Nan pada 28 Desember 2026, supaya pelajaran yang belum membahas jenis kata tidak tampak seperti layar lain yang ungu.
- Judul berukuran 56 kalau paling panjang 18 huruf, selain itu 46. Kalau kata terpanjangnya tetap tidak muat, misalnya di layar kecil, judulnya mengecil supaya tidak terpotong di tengah kata.
- `gambaran` dan `poin` berasal dari berkas pelajaran, tahapnya dari `jalur.json`, dan judul pelajaran sebelumnya dari `kurikulum/kurikulum.json`.
- Kata di kartunya kata pertama di `langkah`, atau `kata` di berkas pelajaran kalau diisi.
- "Sudah dipelajari" hanya tampil kalau pelajaran sebelumnya sudah lulus dan berkasnya ada.
- Ruas di atas penjelasan singkat berwarna kuning untuk pelajaran yang sudah lulus, bukan untuk semua yang letaknya lebih awal.
- Kedua halaman ini tidak masuk hitungan bagian. Penjelasan pertama tetap bagian 1 dari 5.
- Di kartu fi'il dan huruf, katanya selalu di atas panel muda, karena bagian yang ditandai tidak terbaca langsung di atas jingga atau hijau.

`test/judul_pelajaran_test.dart` membandingkan dua belas papan desainnya.

## Teori sebelum penjelasan

Empat halaman di setiap pelajaran: Arti, Ciri-ciri, Lebih dalam, dan Coba. Dipilih Nan pada 30 Desember 2026, supaya istilahnya dijelaskan dulu sebelum masuk contoh. Isi dan aturannya ada di `data/pelajaran/README.md`.

- Di antara halaman itu ada uraian dari `teori.uraian`, satu halaman untuk satu hal: "Bayangkan begini" sesudah Arti, lalu penjelasan dasar, tabel, langkah, bedah contoh, dan yang sering keliru sesudah Lebih dalam. Diminta Nan pada 1 Januari 2027, supaya orang awam mendapat penjelasan yang detail. Tabel selalu didahului penjelasannya.
- Uraian tidak menambah penanda di kepala. Yang di Lebih dalam ditulis "Penjelasan 1 dari 5".
- Halaman Coba tidak dinilai dan tidak dicatat di kemajuan. Pilihan yang keliru boleh diganti sampai benar, dan tombol Lanjut menyala setelah benar.
- Semua halamannya tidak masuk hitungan bagian. "Baca lagi" di cek paham kembali ke penjelasan, bukan ke teori.
- Warna kartunya mengikuti `warna` pelajaran. Untuk fi'il dan huruf, kata di Arti dan Ciri-ciri ada di atas panel muda, dan bagian yang ditandai berwarna jingga tua atau hijau tua. Teks yang menyebut warnanya harus ikut, misalnya “bagian jingga tua”, bukan “bagian biru”.
- Papan fi'il dan huruf memakai contoh 3.3 dan 4.2 di `test/data/teori`. Setelah berkas pelajarannya ada, tesnya boleh memakai berkas itu, dan papannya disesuaikan kalau isinya berbeda.

`test/teori_test.dart` membandingkan 59 papan desainnya, memastikan semua pelajaran muat tanpa digulir di 390 × 844, dan memainkannya di 320 × 568 dengan huruf sampai dua kali lipat.

## Nama materi

Nama materi tetap terlihat di atas garis kemajuan selama penjelasan, cek paham, ringkasan, dan latihan (`lib/komponen/label_materi.dart`). Dipilih Nan pada 28 Desember 2026.

- Penjelasan dan cek paham memakai `pendek` di berkas pelajaran, atau `judul` kalau judulnya paling panjang 25 huruf.
- Ringkasan dan latihan memakai nama sesinya. Untuk sesi berisi beberapa pelajaran, namanya `pendek` di `jalur.json`, misalnya "Tanda isim" untuk 2.2 dan 2.3. Nama itu tidak boleh menyebut jawaban soalnya, seperti "tanwin".
- Di putaran latihan, namanya berganti mengikuti asal setiap soal. Soal dari penutup memakai "Penutup Tahap 1".
- Penutup tahap dan ulangan harian belum memakainya, karena belum digambar di desain.

Sesi yang diulang tidak menyalakan kata baru, jadi judul hasilnya "Sesi hari ini selesai". Bagian "Diulang besok" berisi semua yang dijadwalkan besok: soal yang keliru menurut yang dilatih, misalnya "Tanda ال", lalu kosakatanya di satu baris. Bagian ini tidak tampil kalau besok tidak ada ulangan.

`test/sesi_test.dart` memainkan 2.2 dan 2.3 dari Beranda sampai selesai, dan mencocokkan setiap layar yang belum dijawab dengan papan desainnya.

`test/tahap_1_test.dart` memainkan seluruh Tahap 1 seperti penguji: dari aplikasi yang baru dipasang, satu sesi, ulangannya, dan satu putaran latihan setiap hari, sampai penutupnya.
