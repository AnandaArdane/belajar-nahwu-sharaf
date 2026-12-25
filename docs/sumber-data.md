# Sumber data

| Data | Sumber | Syarat pakai |
| --- | --- | --- |
| Teks ayat | [Tanzil](https://tanzil.net) | CC BY 3.0. Teks tidak diubah, sumber dan tautan dicantumkan |
| Jenis kata, akar, bentuk | [Quranic Arabic Corpus 0.4](https://corpus.quran.com/download/default.jsp) | GPL. Data tidak diubah, sumber dan tautan dicantumkan |
| Kedudukan i'rab | [Quranic Treebank](https://github.com/NoorBayan/Quranic) | MIT. Dipakai setelah disaring |
| Arti ayat | [QuranEnc](https://quranenc.com), terjemah Kompleks King Fahd | Tidak diubah, sumber dan nomor versi dicantumkan |

Yang tampil di layar Sumber data berasal dari `data/materi/sumber.json`. Setiap sumber menyebut `berkas` yang diambil darinya, dan pemeriksa di `alat/sumber` gagal kalau ada folder di `data/sumber` atau huruf di `aset/font` yang belum tercantum, atau versi arti ayatnya berbeda dari `data/arti`. Menambah sumber cukup di berkas itu.

Arti per kata dari pihak lain belum dipakai karena sumber dan lisensinya belum jelas.

Berkas asli yang sudah diunduh ada di [`data/sumber`](../data/sumber/README.md), lengkap dengan versi, lisensi, dan cara memeriksa keutuhannya.

Tabel kata yang disusun dari teks Tanzil dan data morfologi ada di [`data/olahan`](../data/olahan/README.md). Isi pelajaran dan soal mengambil teks, jenis, akar, dan bentuk kata dari sana.

Kedudukan isim yang sudah disaring ada di `data/olahan/irab-isim.tsv`, dan cara menyaringnya di [`alat/irab-isim`](../alat/irab-isim/README.md).

Arti ayat yang siap dipakai aplikasi ada di [`data/arti`](../data/arti/README.md).

Arti kata yang diajarkan, beserta rujukannya ke arti ayat, ada di [`data/kosakata`](../data/kosakata/README.md).

Isi pelajaran yang disusun dari semua data itu, beserta format dan pemeriksanya, ada di [`data/pelajaran`](../data/pelajaran/README.md).
