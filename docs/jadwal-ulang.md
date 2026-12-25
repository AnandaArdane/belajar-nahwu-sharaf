# Jadwal ulang

`lib/data/jadwal_ulang.dart` menghitung kapan sebuah bahan muncul lagi. Hitungannya tanpa layar dan tanpa jam sendiri, jadi bisa diuji untuk tanggal mana pun. Hasilnya disimpan oleh [`Kemajuan`](kemajuan.md). Layarnya dikerjakan di C14.

## Aturan

- Jedanya 1, 3, 7, 14, 30, lalu 60 hari, di `jedaUlang`. Setiap kali diingat, bahan naik ke jeda berikutnya. Setelah 60 hari jedanya tetap 60.
- Yang keliru atau dijawab "Saya belum yakin" muncul lagi besok, dan jedanya mulai dari awal.
- Jawaban benar sebelum waktunya tidak menaikkan jeda. Jadi soal keliru yang dibetulkan di akhir antrean tetap muncul besok.
- Yang terlewat tetap menunggu, dan jeda berikutnya dihitung dari hari dijawab.
- Hari berganti tengah malam menurut jam ponsel.
- Kalau sisa harinya jauh melebihi jedanya, tanggal ponsel pernah terlalu maju. Bahan itu diulang hari itu juga.

Jeda 1, 3, dan 7 hari mengikuti contoh di desain. Jeda sesudahnya pilihan C13 dan bisa diubah tanpa merusak simpanan, karena yang disimpan nomor tingkat dan tanggalnya.

## Yang masuk jadwal

| Bahan | Id | Mulai |
| --- | --- | --- |
| Kosakata | `kata:kitab` | Sehari setelah cek paham pelajarannya lulus. Kata yang baru ditambahkan ke pelajaran lama ikut masuk |
| Kosakata yang keliru di latihan | `kata:kitab` | Kembali ke jeda pertama, sehari setelah latihannya selesai |
| Soal latihan atau penutup yang keliru | `soal:2.3/ketuk-1`, `soal:tahap-1/tutup-1` | Sehari setelah latihannya selesai |

## Memakainya di layar

```dart
final jadwal = kemajuan.jadwalUlang(materi.pelajaranKosakata);
jadwal.jatuhTempo; // id yang diulang hari ini
await kemajuan.catatUlang(jadwal, id, benar: true); // setiap kali dijawab
kemajuan.jadwalUlang(materi.pelajaranKosakata).berikutnya; // {1: [...], 3: [...]}
```

- `jatuhTempo` berisi semuanya, dari jeda terpendek lalu yang paling lama terlewat. Kalau layarnya membatasi jumlah soal sehari, ambil dari depan.
- `berikutnya` untuk bagian "Muncul lagi": kuncinya sisa hari, dan 1 berarti besok.
