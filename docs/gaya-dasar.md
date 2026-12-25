# Gaya dasar

Layar dan latihan disusun dari bagian di bawah. Warna dan ukuran tulisan tidak ditulis ulang di layar.

| Berkas | Isi |
| --- | --- |
| `lib/gaya/warna.dart` | `Warna`, dan `JenisKartu` untuk warna kartu menurut jenis kata |
| `lib/gaya/huruf.dart` | `Huruf`, gaya tulisan Latin. Teks Arab memakai `TeksArab`, lihat `docs/teks-arab.md` |
| `lib/gaya/tema.dart` | `temaAplikasi`, dipasang di `MaterialApp` |
| `lib/komponen/tombol.dart` | `Tombol` (`utama`, `maju`, `garis`), `TombolIkon`, `TombolTeks` |
| `lib/komponen/kartu.dart` | `KartuKata`, `PanelKartu`, `KartuKeterangan`, `KartuPilihan` |
| `lib/komponen/ikon.dart` | `Ikon`. Ikon baru ditambah di `GambarIkon`, titiknya disalin dari desain |

- **Warna dari data.** Nilai `warna` di berkas pelajaran dibaca dengan `JenisKartu.values.byName`.
- **Bagian yang ditandai.** Kartu hanya menyediakan warnanya, `JenisKartu.tanda`. Cara menandainya urusan teks Arab. Di kartu fi'il dan huruf, kata selalu diletakkan di `PanelKartu` supaya terbaca.
- **Tinggi.** `tinggi` pada kartu adalah tinggi paling kecil. Kartu memanjang kalau hurufnya diperbesar di pengaturan ponsel.
- **Jarak antarhuruf.** Gaya tulisan baru memakai `Huruf`, atau mengisi `letterSpacing: 0`. Tanpa itu Material merenggangkan hurufnya dan lebarnya tidak cocok dengan desain.

Semuanya tampil di satu layar contoh, `test/contoh_gaya.dart`, dengan gambar golden `test/gambar/gaya.png`. Untuk membukanya di ponsel:

```sh
flutter run -t test/uji_gaya.dart --dart-define=CONTOH="$(base64 < test/data/gaya.json | tr -d '\n')"
```
