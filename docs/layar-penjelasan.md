# Layar penjelasan

`LayarPenjelasan` di `lib/layar/penjelasan.dart` menampilkan `langkah` dari satu berkas di `data/pelajaran/`. Tidak ada isi pelajaran di kodenya, jadi pelajaran baru cukup ditambah sebagai berkas.

| Berkas | Isi |
| --- | --- |
| `lib/data/pemuat.dart` | `Pemuat` membaca berkas dari dalam aplikasi, termasuk daftar pelajaran yang ada |
| `lib/data/pelajaran.dart` | `Pelajaran`, `Langkah`, `Visual`, `KataArab`. Bidang yang belum dipakai layar mana pun belum dibaca |
| `lib/komponen/kepala_pelajaran.dart` | Baris atas: keluar, kemajuan, dan pintasan. Di desain, cek paham dan ringkasan memakai baris yang sama |
| `lib/komponen/kartu_visual.dart` | Kartu untuk keempat jenis visual dan keempat warna |
| `lib/komponen/kalimat.dart` | Kalimat dengan istilah bergaris titik yang membuka ringkasannya |
| `lib/komponen/kamus_istilah.dart` | `KamusIstilah`, tempat kalimat dengan `tautkan` mencari istilah yang tidak ditautkan di datanya |

- **Istilah.** Di penjelasan dan ringkasan, tautannya ditulis di data. Di penjelasan jawaban dan keterangan kata di layar Ayat, sebutan pertama setiap istilah ditautkan sendiri. Petunjuk sebelum soal dijawab tidak ditautkan, supaya ringkasannya tidak membocorkan jawaban. Judul, tombol, dan label juga tidak.
- **Visual baru.** Daftarkan pembacanya di `_visual`, lalu tampilannya di `KartuVisual`. Kalau tampilannya belum ada, kodenya tidak bisa dibangun. Pemeriksanya didaftarkan di `VISUAL` di `alat/pelajaran/periksa.mjs`.
- **Ukuran kata** mengikuti isi: baris yang memuat frasa lebih kecil daripada baris satu kata. Kalau tetap tidak muat, katanya mengecil atau turun ke bawah label.
- **Font di kartu.** Kalau contoh pertama bertanwin, semua baris memakai Baloo Bhaijaan 2 seperti di desain. Selain itu dipilih `TeksArab`.
- **Label "Baru"** (`lib/komponen/label_baru.dart`) menandai kata yang `pelajaran`-nya di `data/kosakata/` sama dengan pelajaran yang dibuka. Tampil di penjelasan dan di `baris` ringkasan, tidak di `selain`, cek paham, dan latihan. Kata yang ditulis dengan `lokasi` menyebut kosakatanya di `dari`. Dipilih Nan pada 28 Desember 2026.
- **`bagian`** diisi [`LayarSesi`](sesi.md), karena satu sesi bisa berisi lebih dari satu pelajaran. Di desain, 2.2 dan 2.3 menjadi satu sesi lima bagian.

`test/penjelasan_test.dart` membandingkan 15 papan desain, dan membuka semua pelajaran di `data/` di layar 320 × 568 dengan huruf sampai dua kali lipat. Kartu fi'il dan huruf memakai contoh di `test/data/pelajaran/` karena pelajarannya belum ada.

Untuk mencobanya di ponsel:

```sh
flutter run -t test/uji_penjelasan.dart
```
