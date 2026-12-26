# Putaran latihan

Sepuluh soal campuran sesudah sesi hari ini, dan bisa diulang terus. Dibuka dari tombol "Latihan lagi" di Beranda, di hasil sesi, dan di penjelasan sesi yang terbuka besok.

| Berkas | Isi |
| --- | --- |
| `data/bank/` | Soal tambahan menurut pelajarannya, lihat [Bank soal](../data/bank/README.md) |
| `lib/latihan/putaran.dart` | `BahanPutaran` menyusun soalnya, `LatihanPutaran` menampilkannya |
| `lib/layar/putaran.dart` | `LayarPutaran`: soal, lalu hasilnya |

## Isi satu putaran

Bahannya semua soal latihan, penutup, dan bank yang materinya sudah selesai dipelajari. Soal bank ikut setelah cek paham pelajarannya lulus.

| Asal | Banyaknya | Kalau kurang |
| --- | --- | --- |
| Materi hari ini | 5 | Diisi materi sebelumnya |
| Materi sebelumnya | 3 | Diisi materi hari ini |
| Pernah keliru | 2 | Diisi materi sebelumnya |

- Yang belum pernah muncul didahulukan, lalu yang paling lama tidak muncul. Soal di sesi dan di ulangan ikut dihitung.
- Paling banyak dua soal sejenis berturut-turut, selama bahannya cukup. Jenisnya dikenali dari kelas latihannya, jadi jenis baru langsung ikut tanpa didaftarkan di sini.
- Putarannya lebih pendek kalau bahannya kurang dari sepuluh. Soal yang sama tidak muncul dua kali.
- Susunannya sama selama kemajuannya sama.

## Jawaban

- Setiap jawaban langsung [dicatat](kemajuan.md), jadi putaran yang ditinggal tidak menghapusnya. Putaran itu sendiri baru dihitung setelah selesai.
- Yang keliru muncul lagi di akhir putaran dan di ulangan besok. Yang benar tidak menunda ulangannya.
- "Langsung benar" berarti benar pada jawaban pertama. Babak pasangkan arti dihitung satu soal, dan tidak langsung benar kalau ada kata yang keliru di dalamnya.
- Mulai putaran ketiga di hari yang sama, tombol utamanya menjadi "Cukup untuk hari ini". Batasnya `putaranCukup`.

`test/putaran_test.dart` membandingkan kedelapan papannya, menguji susunannya dengan isi aplikasi yang sebenarnya, dan memainkan tiga putaran dari Beranda.
