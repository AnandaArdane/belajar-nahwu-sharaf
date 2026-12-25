# Cek paham

`LayarCekPaham` di `lib/layar/cek_paham.dart` menampilkan bidang `cek` dari satu berkas pelajaran. Bentuk datanya ada di [README isi pelajaran](../data/pelajaran/README.md).

| Berkas | Isi |
| --- | --- |
| `lib/data/cek_paham.dart` | `CekPaham` dan `SoalCek`. Penjelasan setiap pilihan sudah disusun saat berkasnya dibaca |
| `lib/layar/cek_paham.dart` | Layar, hitungan benar berturut-turut, dan tampilan kedua jenis soal |
| `lib/komponen/kerangka_soal.dart`, `lib/komponen/umpan_balik.dart` | Susunan layar dan penjelasan jawaban, dipakai bersama latihan |

- **Lulus** setelah `syaratLulus` (2) jawaban benar berturut-turut. Jawaban keliru dan "Saya belum yakin" mengembalikan hitungan ke nol. Setelah soal terakhir, soalnya kembali ke awal sampai lulus. Tidak ada tombol lewati.
- **Yang membuka layar** mengisi `bagian`, `bacaLagi`, `lanjut`, dan tulisan tombolnya (`namaLanjut`), karena bagian berikutnya bisa pelajaran lain, ringkasan, atau latihan.
- **Kemajuan.** `lulus` dipanggil begitu lulus, untuk [disimpan](kemajuan.md).
- **"Tandai"** hanya tampil kalau `tandai` diisi. Lembarnya dibuat di task B9.
- **Jenis baru.** Daftarkan pembacanya di `_jenis`, lalu tampilannya di `LayarCekPaham`. Pemeriksanya didaftarkan di `CEK` di `alat/pelajaran/soal.mjs`.
- **Font pilihan.** Kalau ada satu saja pilihan bertanwin dhammah, semua pilihan di cek paham itu memakai Baloo Bhaijaan 2 seperti di desain. Dengan begitu bentuk hurufnya tidak membocorkan jawaban.

`test/cek_paham_test.dart` membandingkan 12 papan desain, menguji alurnya, dan membuka semua soal di layar 320 × 568 dengan huruf sampai dua kali lipat. Cek paham fi'il dan huruf memakai contoh di `test/data/pelajaran/` karena pelajarannya belum ada. Penjelasan di kedua contoh itu hanya dicocokkan dengan soal yang tergambar di desain.

Untuk mencobanya di ponsel, dari penjelasan sampai pelajaran berikutnya terbuka:

```sh
flutter run -t test/uji_cek_paham.dart
```
