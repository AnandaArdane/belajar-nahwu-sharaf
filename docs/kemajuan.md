# Kemajuan belajar

`Kemajuan` di `lib/data/kemajuan.dart` menyimpan hasil belajar di ponsel, menurut id pelajaran. Tidak ada akun, server, atau izin internet.

```dart
final kemajuan = await Kemajuan.buka(); // sekali, saat aplikasi dibuka
kemajuan.sudahLulus('2.2');
await kemajuan.catatLulus('2.2');
await kemajuan.catatLatihan('2.2', keliru);
```

- **Lulus** dicatat dari `LayarCekPaham.lulus`, yang dipanggil begitu dua jawaban benar tercapai. Jadi kemajuannya aman walaupun aplikasi ditutup sebelum tombol lanjut diketuk. Mengulang pelajaran tidak mengganti waktu lulusnya.
- **Latihan** dicatat dari `selesai` di `LayarLatihan`, dengan id pelajaran terakhir di [sesinya](sesi.md). Yang disimpan hasil terakhir: waktunya dan id soal yang pernah keliru. Soal itu juga masuk [jadwal ulang](jadwal-ulang.md).
- **Latihan di luar sesi** dicatat dengan `catatLatihanBebas`, di bidang `bebas`: waktu terakhir setiap latihan, menurut id soal pertamanya. Lihat [Pilihan latihan](pilihan-latihan.md).
- **Pertama kali latihan selesai** disimpan di `pertama` dan tidak berganti saat diulang. Untuk penutup tahap, ini yang mengunci hari itu. Simpanan lama tidak punya bidang ini, dan dianggap bukan hari ini.
- **Penutup tahap** dicatat seperti latihan, dengan id `tahap-1` dan seterusnya.
- **Hari belajar** dicatat bersama semuanya, menurut tanggal di ponsel. `belajarPada(hari)` dipakai "Pekan ini" di [Beranda](beranda.md).
- **Ulangan harian** mencatat hari belajar lewat `catatUlanganSelesai`, setelah semua soalnya selesai.
- **Soal yang muncul** dicatat waktunya di `muncul`, dalam detik sejak 1970, dari sesi, ulangan, pilihan latihan, dan [putaran latihan](putaran-latihan.md).
- **Hari ini** di `harian`: banyaknya putaran yang selesai, dan apakah ulangannya sudah selesai. Isinya dianggap kosong begitu tanggalnya berganti.
- **Hari libur** diganti dengan `gantiLibur` dan dibaca dengan `liburPada(hari)`. Yang disimpan setiap perubahan beserta tanggal mulainya, jadi hari yang sudah lewat tidak berubah. `hari` 1 sampai 7 untuk Senin sampai Ahad, 0 untuk tanpa hari libur. Bidang ini belum ada selama hari liburnya masih Jumat bawaan.
- **Jadwal ulang** dicatat dari `catatLatihan` dan `catatUlang`: tingkat jedanya dan tanggal muncul lagi.
- **Tidak disimpan:** langkah penjelasan yang sedang dibaca, dan cek paham atau latihan yang belum selesai. Bagian itu dimulai dari awal lagi.
- `Kemajuan` adalah `ChangeNotifier`, jadi layar bisa ikut berubah saat ada hasil baru.

## Bentuk simpanan

Satu teks JSON di `shared_preferences`, dengan kunci `kemajuan`:

```json
{
  "format": 1,
  "pelajaran": {
    "2.2": {
      "lulus": "2026-12-25T07:00:00.000Z",
      "latihan": {
        "waktu": "2026-12-25T07:10:00.000Z",
        "pertama": "2026-12-25T07:10:00.000Z",
        "keliru": ["ketuk-1"]
      },
      "bebas": { "buru-1": "2026-12-25T08:00:00.000Z" }
    }
  },
  "hari": ["2026-12-25"],
  "ulang": {
    "soal:2.3/ketuk-1": { "tingkat": 0, "tempo": "2026-12-26" }
  },
  "libur": [{ "mulai": "2026-12-25", "hari": 7 }],
  "muncul": { "soal:2.3/ketuk-1": 1798182600 },
  "harian": { "hari": "2026-12-25", "putaran": 2, "ulangan": true }
}
```

- Bidang baru boleh ditambah tanpa menaikkan `format`. Pelajaran dan bidang yang tidak dikenal tetap disimpan.
- Kalau arti bidang yang sudah ada berubah, naikkan `formatKemajuan` dan ubah simpanan lama saat dibaca. Kalau tidak, kemajuan pengguna dianggap tidak terbaca.
- Simpanan yang tidak terbaca dipindah ke kunci `kemajuan-rusak`, lalu aplikasi mulai dari kosong.

## Mencobanya di ponsel

Jalankan aplikasinya dengan `flutter run`, luluskan cek paham 2.2, tutup aplikasinya, lalu buka lagi. "Lanjutkan sesi" membuka penjelasan 2.3.
