# Aturan kerja

Satu sesi mengerjakan satu task dari [rencana development](https://claude.ai/artifact/8nW4TGf9mJuXiWwv6cUMjr).

1. Baca berkas ini, `docs/keputusan.md`, dan task-nya. Buka berkas lain hanya kalau task itu memerlukannya.
2. Kerjakan task itu saja. Masalah lain dicatat sebagai task baru di rencana, tidak diperbaiki di sesi yang sama.
3. Kalau task terlalu besar untuk satu sesi, pecah dulu di rencana.
4. Task selesai kalau tanda selesainya terbukti. Setelah itu, centang di rencana.
5. Kerjakan di branch, buka PR, dan merge sendiri tanpa menunggu Nan begitu semua pemeriksaan lulus dan hasilnya sesuai spec, yaitu tanda selesai task-nya terbukti. Kalau PR-nya mengubah tampilan, merge hanya setelah layarnya terbukti pixel perfect menurut bagian di bawah. Nan menyerahkan keputusan merge sepenuhnya kepada sesi dengan dua syarat itu, jadi jangan memintanya lewat kartu atau pesan. Kalau yang belum terbukti hanya percobaan Nan di perangkat, PR boleh digabung dan task-nya belum dicentang sampai Nan mencobanya. Pengecualiannya task yang intinya memang uji di ponsel, seperti P3: PR-nya menunggu hasil uji. Jangan merge dengan pemeriksaan yang gagal, dan jangan melewati atau melemahkan tes supaya lulus.
6. Tetap butuh persetujuan Nan: mengunggah ke toko aplikasi, menghapus data atau repo, dan mengubah keputusan di `docs/keputusan.md`.

## Pixel perfect

Acuannya [desain](https://claude.ai/artifact/DM5hVbBAB1bqVq5yeDhh1j), kanvas 390 × 844. Nilai ukuran, warna, jarak, dan font diambil dari berkas `project/*.dc.html` di desain, bukan ditaksir dari gambar. Halaman "Pelajaran versi lama", "Versi layar tanda", dan "Variasi huruf Arab" di kanvas bukan acuan.

- Setiap layar punya tes golden 390 × 844 untuk setiap keadaan yang digambar di desain, misalnya belum dijawab, benar, dan keliru.
- Hasilnya dibandingkan dengan gambar desain: posisi dan ukuran elemen berselisih paling banyak 1 px, dan warna sama persis. Beda halus di tepi huruf karena mesin gambarnya berbeda boleh. Lampirkan perbandingannya di PR. Caranya ada di `docs/acuan-desain.md`.
- Di ukuran layar lain, susunannya menyesuaikan tanpa teks terpotong.
- Bug di desain tidak ditiru, misalnya teks terpotong, kontras kurang, harakat hilang, atau alur buntu. Perbaiki seperlunya, lalu catat di `docs/bug-desain.md`: layar, masalah, dan perbaikannya.
- Layar yang belum ada desainnya tidak dikarang di kode. Catat sebagai task desain dulu.

## APK

- Nan harus selalu bisa mengunduh APK terbaru dari [GitHub Releases](https://github.com/AnandaArdane/belajar-nahwu-sharaf/releases). APK dibuat otomatis di GitHub Actions setiap kali aplikasi di `main` berubah. Otomatisasinya dikerjakan di task P7. Sebelum P7 selesai, sesi yang mengubah tampilan melampirkan APK di threadnya.
- Titik uji A7, B10, dan E15 mendapat rilis bernomor versi yang tidak ditimpa. Semuanya ditandai prarilis sampai rilis resmi di R5.
- Nomor build selalu naik, dan APK ditandatangani dengan kunci yang sama, supaya bisa dipasang di atas versi lama tanpa menghapus kemajuan. Kuncinya disimpan di GitHub Secrets, tidak pernah di repo.
- Jangan menggabungkan perubahan yang membuat APK gagal dibuat.

## Isi terpisah dari kode

- Pelajaran, soal, istilah, kosakata, dan surah penutup berada di berkas data. Tidak ada isi pelajaran atau teks Arab yang ditulis langsung di kode Dart.
- Menambah pelajaran, tahap, atau surah cukup dengan menambah berkas data, tanpa mengubah kode.
- Layar dan latihan dibuat sebagai komponen yang menerima data. Jenis latihan baru didaftarkan di satu tempat.
- Format data punya nomor versi dan pemeriksa otomatis. Berkas yang salah gagal di pemeriksaan, bukan di ponsel pengguna.
- Kemajuan pengguna disimpan menurut id pelajaran, supaya tidak hilang saat data ditambah. Id yang sudah dirilis tidak diganti.

## Isi dan data

- Jangan mengubah teks ayat atau berkas data sumber. Kata yang meragukan dilewati, bukan diperbaiki sendiri.
- Jangan menampilkan ayat yang harakat atau katanya sengaja disalahkan.
- Soal dan penjelasan hanya memakai materi yang sudah diajarkan sampai pelajaran itu.
- Kunci jawaban berasal dari data atau rujukan yang disebut, bukan dari ingatan.
- Bidang `kunci` di kurikulum: `Otomatis` diambil dari data, `Disaring` diambil setelah lolos pencocokan, `Kurasi` dipilih satu per satu dengan rujukan.

## Repo ini terbuka untuk umum

Jangan menyimpan kunci, kata sandi, keystore, atau data pribadi.
