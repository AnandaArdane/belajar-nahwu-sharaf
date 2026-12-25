# Soal yang ditandai

Pengguna menandai soal yang meragukan setelah menjawabnya, lalu menyalin daftarnya sendiri. Tidak ada yang dikirim aplikasi.

| Berkas | Isi |
| --- | --- |
| `lib/data/tanda.dart` | `DaftarTanda` menyimpan, `Penanda` menghubungkan soal dengan daftarnya |
| `lib/komponen/lembar_tandai.dart` | Lembar "Apa yang meragukan?" |
| `lib/layar/tanda.dart` | Daftar soal yang ditandai |
| `lib/layar/sumber.dart` | Sumber data, dibuka dari tombol di kanan atas Jalur |

## Memakainya di layar soal

Isi `tandai` di `LayarCekPaham` atau `LayarLatihan`:

```dart
tandai: Penanda(tanda, AsalSoal.latihan('2.3')),
```

Tempat lain memakai `AsalSoal(id, nama)`. `nama` tampil di daftar, misalnya "Penutup Tahap 1", dan `id` harus tetap sama antarversi. Jenis latihan baru mengisi `kataSoal`, yaitu kata Arab yang tampil di daftar.

## Bentuk simpanan

Satu teks JSON di `shared_preferences`, dengan kunci `tanda`:

```json
{
  "format": 1,
  "soal": [
    { "id": "2.2/cek/cek-1", "asal": "Pelajaran 2.2, cek paham", "kata": "…", "alasan": "jawaban" }
  ]
}
```

- `id` adalah id asal ditambah id soal di berkas data. Id-nya ikut tersalin supaya soalnya mudah dicari.
- `alasan`: `arti`, `jawaban`, `penjelasan`, atau `tulisan`.
- Menandai soal yang sama lagi hanya mengganti alasannya.
- Simpanan yang tidak terbaca dipindah ke kunci `tanda-rusak`, lalu daftarnya mulai dari kosong.
