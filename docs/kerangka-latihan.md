# Kerangka latihan

`LayarLatihan` di `lib/layar/latihan.dart` menjalankan daftar latihan dari berkas pelajaran atau penutup. Kerangka mengurus kemajuan, urutan soal, dan pengulangan soal yang keliru. Jenis latihan hanya mengurus tampilan dan jawaban satu soal.

| Berkas | Isi |
| --- | --- |
| `lib/latihan/latihan.dart` | `Latihan`, kelas dasar semua jenis, dan `Giliran`, hubungan satu soal dengan kerangkanya |
| `lib/latihan/daftar.dart` | Satu-satunya tempat mendaftarkan jenis latihan |
| `lib/latihan/antrean.dart` | Urutan soal, tanpa tampilan |
| `lib/latihan/soal_beruntun.dart` | Soal dengan satu kartu dan pilihan arti. Dipakai juga oleh ulangan harian |
| `lib/latihan/ulang.dart` | Soal [ulangan harian](jadwal-ulang.md#layar-ulang) |
| `lib/latihan/putaran.dart` | Soal [putaran latihan](putaran-latihan.md) |
| `lib/latihan/arti_ayat.dart` | Jenis `arti-ayat`, contoh jenis yang lengkap |
| `lib/latihan/buru.dart` | Jenis `buru`: mencari kata di dalam ayatnya |
| `lib/latihan/pasang_arti.dart` | Jenis `pasang-arti`: memasangkan lima kata dengan artinya |
| `lib/latihan/pilih_arab.dart` | Jenis `pilih-arab`: memilih kata Arab dari artinya |
| `lib/latihan/cari_arti.dart` | Jenis `cari-arti`: mengetuk kata di ayat dari artinya |
| `lib/latihan/pilah.dart` | Jenis `pilah`: memilih isim, fi'il, atau huruf untuk kata yang menyala |
| `lib/latihan/tashrif.dart` | Jenis `tashrif`: memilih bentuk fi'il untuk satu pelaku |
| `lib/latihan/akar.dart` | Jenis `akar`: detektif akar, memilih tiga huruf akar satu kata |
| `lib/latihan/kenapa.dart` | Jenis `kenapa`: memilih alasan harakat akhir satu isim di ayatnya |
| `lib/latihan/bedah.dart` | Jenis `bedah`: memilih kedudukan beberapa kata di satu ayat, dengan bantuan bertahap |
| `lib/latihan/kembar.dart` | Jenis `kembar`: memilih satu dari dua kata yang mirip |
| `lib/latihan/ketuk_tanda.dart` | Jenis `ketuk-tanda`. Tampilannya di [`KetukTanda`](latihan-ketuk.md) |
| `lib/komponen/kerangka_soal.dart` | Judul, isi, penjelasan, dan tombol. Bergulir sendiri ke penjelasannya di layar kecil |
| `lib/komponen/umpan_balik.dart` | Penjelasan jawaban |
| `lib/komponen/kerangka_panel.dart` | Susunan lain: soal di tengah, dan panel petunjuk atau hasil yang selalu terlihat di bawah |
| `lib/komponen/kerangka_ungu.dart` | Susunan ketiga: judul dan soal di atas latar ungu, pilihan di tengah, dan panel di bawah |
| `lib/komponen/kepala_latihan.dart` | Tombol keluar dan garis kemajuan |
| `lib/data/isian.dart` | Mengisi `{kunci}` dan isian lain di kalimat dari data |

## Perilaku

- Soal yang keliru atau dijawab "Saya belum yakin" pindah ke akhir antrean, tanpa jawaban lamanya. Latihan baru habis setelah semua soalnya dijawab benar.
- `giliran.ulang` memulai soal yang sama dari awal, untuk tombol "Coba soal ini lagi". Hasil terakhir yang dipakai, tetapi soalnya tetap tercatat pernah keliru.
- Kalau hanya ada satu latihan, garis kemajuan dihitung per soal dan hanya bertambah saat jawabannya benar. Kalau ada beberapa latihan, garisnya dihitung per latihan, seperti "Latihan 1 dari 2" di desain. Kalau satu-satunya latihan hanya punya satu soal, `Latihan.hitungan` boleh membaginya lagi, misalnya lima kata di pasangkan arti.
- `dijawab` dipanggil setiap kali soal dijawab. Ulangan harian memakainya supaya hasilnya tersimpan walaupun ditinggal di tengah jalan.
- `selesai` menerima id soal yang pernah keliru, dan kata yang keliru sebagai `kata:kitab`, untuk disimpan (A6) dan dijadwalkan ulang (C13).
- `putaran` di `LayarLatihan` untuk [putaran latihan](putaran-latihan.md). Jenis latihan memakai `giliran.petunjuk(teks)` untuk petunjuknya dan menambahkan `giliran.kalimatUlang` ke penjelasan yang keliru, supaya soal yang muncul lagi diberi tahu.
- Tombol "Tandai" hanya tampil kalau `tandai` diisi dengan `Penanda`, lihat [tanda.md](tanda.md).

## Menambah jenis latihan

1. Buat satu berkas di `lib/latihan/` berisi turunan `Latihan`: pembaca datanya, `idSoal`, `kataSoal`, dan `tampilkan`.
2. Di tampilannya, panggil `giliran.jawab(benar: ...)` sekali begitu hasilnya diketahui, lalu `giliran.lanjut()` dari tombol di bawah.
3. Isi `namaSoal` dengan yang dilatih, misalnya "Tanda tanwin". Tulisan ini tampil di "Diulang besok".
4. Daftarkan di `lib/latihan/daftar.dart`. Pemeriksa datanya didaftarkan di `LATIHAN` di `alat/pelajaran/soal.mjs`.

Jenis yang belum terdaftar ditolak saat berkasnya dibaca.

## Berburu di ayat

- Soal selesai setelah semua kata di `jawab` ditemukan. Mengetuk kata lain tidak menghentikan soal, tetapi soalnya terhitung keliru dan diulang.
- Warna, bentuk, dan font katanya mengikuti `berarti` dari `syarat` di `data/materi/syarat.json`. Untuk huruf, pemeriksa menolak ayat yang memuat huruf menempel, misalnya بِٱلْقَلَمِ, karena satu ubin jadi punya dua jawaban.
- `arti` di soal boleh dikosongkan. Kalau diisi, teksnya harus sama dengan `data/arti/arti-ayat.json` tanpa nomor catatan kakinya.

## Pasangkan arti

- Satu soal adalah satu babak berisi lima kata. Tulisan dan artinya diambil dari `data/kosakata/`, dan pengingatnya dari `ingat` di berkas latihannya.
- Babaknya tidak diulang. Kata yang keliru atau dijawab "Saya belum yakin" dicatat dengan `giliran.catatKata`, untuk jadwal ulang (C13).
- "Saya belum yakin" membuka pasangan yang sedang dicari. Kalau belum ada yang dipilih, yang dibuka kata pertama yang belum terpasang.
- `alat/pelajaran/uji/pasang-tahap-1.json` memuat ke-40 kata Tahap 1 dalam delapan babak. Di sana `ingat` hanya berisi letak ayatnya. Pengingat yang sebenarnya ditulis bersama isi pelajarannya.

## Pilah kata

- Tampilannya `KerangkaUngu`. Latihan lain yang bagian atasnya ungu memakai kerangka itu juga dan mengisi `kepalaUngu`, supaya baris kemajuannya ikut ungu.
- Kuncinya dicocokkan dengan `data/olahan/potongan.tsv`. Yang menyala harus tepat di batas potongannya dan hanya berisi satu jenis kata, jadi وَإِيَّاكَ dan أَنْعَمْتَ dipotong dulu. ال mengikuti isimnya dan tidak ditanyakan sendiri.
- Nama jenis dan padanannya diambil dari `data/materi/syarat.json`.
- `alat/pelajaran/uji/pilah-fatihah.json` berisi sembilan soal dari al-Fatihah, tiga untuk setiap jenis, seperti di prototipe. Isi pelajarannya sendiri ditulis di C12.

## Mesin tashrif

- Mengetuk pilihan hanya mencobanya: awalan, akhiran, dan katanya berganti. Dinilai setelah "Periksa".
- Awalan dan akhirannya dipecah dari katanya dengan huruf akar, jadi tidak ditulis di berkas. Kotak awalan kosong untuk madhi, karena bentuknya langsung diawali akarnya.
- Pemeriksa hanya menerima fi'il dari ayat yang berdiri sendiri: huruf akarnya tampak berurutan, tanpa huruf atau kata ganti objek yang menempel, bukan majhul, dan mudhari'-nya bukan nashab atau jazm. Keempat pilihannya seakar, sewaktu, dan sewazan.
- Pilihan yang tulisannya juga bisa berarti pelaku yang ditanyakan ditolak, misalnya تَعْبُدُ untuk "dia perempuan".
- Dipakai sejak 3.4. Pelajaran 3.3 baru mengenal tiga pelaku, sedangkan satu soal butuh empat bentuk, jadi latihannya berburu akhiran. Contohnya `test/data/latihan/tashrif-desain.json`.

## Detektif akar

- Jawabannya langsung diperiksa setelah huruf ketiga. Sebelum itu, huruf terakhir bisa dihapus. Yang dibandingkan hurufnya, jadi kedua ل di ٱلْعَـٰلَمِينَ sama-sama diterima.
- Pemeriksa hanya menerima isim dan fi'il yang ketiga huruf akarnya tampak utuh dan berurutan, dengan 4 sampai 8 huruf. Aturannya ada di `alat/pelajaran/akar.mjs`, dan 19.000 lebih kata lolos.
- Yang ditolak: isim tanpa akar di sumbernya, nama, akar yang memuat و, ي, atau hamzah, dan kata yang asalnya diperselisihkan, misalnya شَيْطَـٰن. Akar yang hurufnya berubah menunggu Tahap 9.
- Contohnya ada di `alat/pelajaran/uji/akar.json`. Isi yang sebenarnya ditulis di pelajaran 4.9.

## Kenapa harakatnya begitu?

- Tiga pilihan alasan, dijawab sekali. Alasannya syarat `kedudukan=` di `data/materi/syarat.json`, jadi kedudukan yang belum diajarkan tidak bisa muncul, juga sebagai pengecoh.
- Kuncinya dari `data/olahan/irab-isim.tsv`. Isim yang tidak lolos [saringan i'rab](../alat/irab-isim/README.md) ditolak pemeriksa, misalnya وَٱلْفَتْحُ yang ma'thuf.
- Harakat di judul dan di lingkaran diambil dari bagian kata yang ditandai. Di رَبُّكَ yang ditandai بُّ, bukan كَ.
- `alasan` wajib menyebut kata yang menentukan i'rabnya, misalnya fi'il atau huruf jarnya.
- Kutipan kitab di bawah penjelasannya ditulis sekali di `kaidah` di `syarat.json`, bersama rujukannya.
- `kedudukan=pelaku` dan `kedudukan=dikenai` adalah sebutan sementara di 5.3, sebelum nama fa'il dan maf'ul bih diajarkan di Tahap 6. Keduanya tidak boleh menjadi pilihan bersama nama aslinya, dan pemeriksa menolaknya.
- Contohnya di `alat/pelajaran/uji/kenapa.json`. Isi yang sebenarnya mulai ada di [5.3](../data/pelajaran/5.3.json).

## Bedah ayat

- Satu soal adalah satu ayat. Katanya ditanyakan satu per satu, dan pilihan yang keliru boleh diganti.
- Ada tiga bantuan untuk setiap kata: jenisnya, 'amilnya, lalu contoh yang mirip. "Saya belum yakin" baru muncul setelah ketiganya terbuka.
- Kata yang sempat keliru atau dijawab belum yakin ditanyakan lagi di akhir ayat, dengan bantuan tertutup. Jawaban benar dengan bantuan tidak diulang.
- Antrean katanya diurus `bedah.dart` sendiri, jadi `giliran.jawab` dipanggil dengan `tuntas: true`. Ayatnya tercatat pernah keliru dan masuk jadwal ulang, tetapi tidak diulang dari awal.
- Bantuan yang dihitung di hasil adalah yang terbanyak dari semua putaran kata itu. Jumlahnya tidak disimpan.
- Kedudukan, tanda, dan 'amilnya dicocokkan pemeriksa dengan `data/olahan/irab-isim.tsv`, juga kedudukan contohnya. Kitab i'rab yang dipakai mencocokkannya ditulis di `rujukan`.
- Isinya ada di [11.5](../data/pelajaran/11.5.json), untuk al-Falaq ayat 4.

## Kembar beda

- Dua kata, dijawab sekali. Yang atas ungu dan yang bawah pudar, dan jawabannya boleh di mana saja. Pemeriksa menolak latihan berisi tiga soal atau lebih yang jawabannya selalu di tempat yang sama.
- Kuncinya dari `syarat`, sekarang `bina=majhul` atau `bina=malum`. Judulnya menyebut syarat itu lewat `{syarat}`.
- Kedua katanya harus seakar, sebentuk, dan sama tempelannya, jadi yang berbeda hanya hal yang ditanyakan. I'rabnya boleh berbeda, misalnya يَخْلُقُ dan يُخْلَقْ. Syarat lain bisa dipakai setelah yang boleh berbeda ditulis di `BEDA` di `alat/pelajaran/kembar.mjs`.
- Kata yang label majhulnya tidak cocok dengan harakatnya ditolak, lihat `berbina` di `alat/pelajaran/rujukan.mjs`.
- Contohnya di `alat/pelajaran/uji/kembar.json`. Isi yang sebenarnya ada di pelajaran 6.7.

## Mencobanya di ponsel

```sh
flutter run -t test/uji_latihan.dart --dart-define=berkas=$(base64 -w0 alat/pelajaran/uji/tahap-1.json)
```

`test/pilah_test.dart` membandingkan papan Pilah, JawabBenar, dan JawabKeliru. `test/tashrif_test.dart` membandingkan papan Tashrif dan JawabTashrif. `test/akar_test.dart` membandingkan papan Akar dan JawabAkar. `test/kenapa_test.dart` membandingkan papan Kenapa dan JawabKenapa. `test/bedah_test.dart` membandingkan semua papan Bedah dengan isi 11.5 yang sebenarnya. `test/kembar_test.dart` membandingkan papan Kembar dan JawabKembar. `test/latihan_test.dart` membandingkan papan Penutup, PenutupSalah, dan semua papan berburu di ayat. `test/pasang_arti_test.dart` membandingkan keempat papan pasangkan arti, lalu memainkan ke-40 kata Tahap 1. Isi papan lain disalin dari desain ke `test/data/latihan/`, termasuk ejaan tanpa tatweel dan arti "milik Allah" yang tidak dipakai di data. Alurnya diuji dengan `alat/pelajaran/uji/tahap-1.json`, yang lolos pemeriksaan isi.
