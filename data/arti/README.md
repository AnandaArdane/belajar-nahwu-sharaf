# Arti ayat

`arti-ayat.json` berisi arti 6.236 ayat dari QuranEnc. Berkas ini dibuat oleh `alat/arti`, jadi jangan diubah dengan tangan.

```json
{
  "format": 1,
  "sumber": { "nama": "…", "kunci": "indonesian_complex", "versi": "1.0.1", "tautan": "…" },
  "ayat": { "1:3": { "arti": "…" }, "1:7": { "arti": "…[9].", "catatan": "[9]. …" } }
}
```

- Kunci ayat adalah `surah:ayat`. Untuk contoh kurikulum `1:7:2-4`, pakai `1:7`.
- `arti` dan `catatan` disalin apa adanya, termasuk nomor catatan kaki seperti `[9]`. `catatan` hanya ada kalau ayatnya punya catatan kaki.
- Artinya untuk satu ayat penuh, bukan per kata.
- Layar yang menampilkan arti ayat perlu mencantumkan `sumber.nama` dan `sumber.versi`.

## Memperbarui

Ganti XML di `data/sumber/quranenc`, perbarui `SHA256SUMS` dan tabel di `data/sumber/README.md`, lalu:

```
cd alat/arti
npm run susun
npm run periksa
npm test
```

Pemeriksanya memastikan semua ayat menurut daftar surah Tanzil punya arti, semua ayat contoh di kurikulum tercakup, dan isinya sama persis dengan XML sumber.
