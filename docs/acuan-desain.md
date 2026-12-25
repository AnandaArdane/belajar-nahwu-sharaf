# Acuan desain

Gambar acuan untuk aturan pixel perfect di `CLAUDE.md`. Sumbernya [desain](https://claude.ai/artifact/DM5hVbBAB1bqVq5yeDhh1j).

| Letak | Isi |
| --- | --- |
| `desain/project/` | Berkas `.dc.html` asli dari desain. Ukuran, warna, jarak, dan font diambil dari sini |
| `desain/acuan/` | Gambar 390 × 844 untuk setiap layar dan keadaan. Dibuat otomatis, jangan diedit |
| `desain/pengecualian.json` | Bagian layar yang sengaja berbeda karena bug di desain |
| `alat/acuan/` | Perintah untuk memperbarui dan membandingkan |

Semua perintah dijalankan dari `alat/acuan`. Sekali saja di awal: `npm install`, lalu `npx playwright install chromium` kalau Chromium-nya belum ada.

## Membandingkan layar aplikasi

1. Tes golden menyimpan gambarnya di `test/golden/`, dengan nama yang sama dengan papan di desain. Contoh: `CekAl.dc.html`, `CekAlSalah.dc.html`, dan `CekAlLulus.dc.html` menjadi `CekAl.png`, `CekAlSalah.png`, dan `CekAlLulus.png`.
2. Di tes itu, atur `tester.view.physicalSize` ke 390 × 844 dan `tester.view.devicePixelRatio` ke 1, lalu muat font aslinya dengan `FontLoader`. Tanpa itu ukuran atau hurufnya tidak akan cocok.
3. Jalankan:

```
npm run bandingkan              # semua gambar di test/golden
npm run bandingkan -- CekAl     # layar tertentu
```

Setiap layar yang tidak sesuai disebut dengan letak perbedaannya, dan perintahnya berakhir dengan kode 1. Gambar berdampingan (desain, aplikasi, letak perbedaan) ada di `alat/acuan/hasil/`, siap dilampirkan di PR.

Yang dianggap berbeda: bidang warna yang tidak sama persis, letak yang bergeser lebih dari 1 px, dan isi yang hilang, termasuk satu harakat atau titik. Beda halus di tepi huruf tidak dihitung. Batasnya diukur dari satu layar yang digambar Flutter 3.50.4, lihat `gambar.mjs`. Teks tipis berwarna pucat bisa lolos, jadi gambarnya tetap perlu dilihat.

Kalau yang berbeda adalah bug desain, catat di `docs/bug-desain.md`, lalu kecualikan kotaknya:

```json
{ "CekAl": [{ "x": 20, "y": 90, "lebar": 350, "tinggi": 60, "alasan": "Judul terpotong di desain" }] }
```

## Memperbarui acuan

Dilakukan saat desain bertambah atau berubah. Papan baru otomatis menjadi acuan, kecuali di halaman yang disebut di `BUKAN_ACUAN` dan papan di `PAPAN_BUKAN_ACUAN` dalam `desain.mjs`.

1. Lihat daftar berkas desain dengan `list_files`. Tulis `canvas.json` dan berkas yang baru atau berubah ke sebuah berkas teks, satu baris per berkas: path dan minimal 12 karakter pertama sha256-nya.
2. Unduh berkas itu dengan `read_file` memakai `paths`. Nama berkas hasil unduhannya bebas.
3. Jalankan `npm run sinkron -- <berkas teks> <folder unduhan>`. Kalau masih ada yang kurang, namanya disebut.
4. Jalankan `npm run ambil`. Hanya gambar yang benar-benar berubah yang ditulis ulang.
5. Periksa gambar yang berubah, lalu commit `desain/`.

`perender.js` menggambar bagian format desain yang dipakai saat ini saja. Kalau desain memakai tag lain, `npm run ambil` berhenti dan menyebut tag-nya.
