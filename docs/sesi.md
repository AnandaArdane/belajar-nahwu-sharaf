# Sesi belajar

Satu sesi adalah satu pelajaran atau lebih yang dikerjakan sekali jalan, lalu ditutup latihannya. Urutannya penjelasan dan cek paham setiap pelajaran, ringkasan kalau ada, lalu latihan.

| Berkas | Isi |
| --- | --- |
| `lib/data/sesi.dart` | `Sesi` dan `susunSesi`, yang mengelompokkan pelajaran |
| `lib/layar/sesi.dart` | `LayarSesi` menjalankan bagiannya satu per satu dan mencatat kemajuannya |
| `lib/layar/ringkasan.dart` | `LayarRingkasan`, dari bidang `ringkasan` |
| `lib/layar/beranda.dart` | `LayarBeranda` membuka sesi pertama yang belum selesai |

- **Pengelompokan dari data.** Pelajaran yang `latihan`-nya kosong satu sesi dengan pelajaran sesudahnya. Jadi 2.2 dan 2.3 menjadi satu sesi lima bagian seperti di desain, dan pelajaran baru cukup ditambah sebagai berkas.
- **Tombol setelah lulus** bertuliskan "Lanjut ke tanwin" kalau pelajaran sesudahnya punya `sebutan`. Selain itu "Lanjut", "Lihat ringkasan", atau "Mulai latihan".
- **Melanjutkan.** Sesi dibuka di bagian pertama yang belum selesai menurut [kemajuan](kemajuan.md). Latihan yang ditinggal di tengah jalan dimulai lagi dari ringkasan.
- **Keluar.** Tombol silang dan tombol kembali Android menuju Beranda.

Beranda baru berisi bagian "Sesi hari ini". Kepala, pekan ini, dan menunya dikerjakan di B7. Layar "Sesi selesai" di desain belum dibuat, karena aturan kata yang menyala belum ada di data dan jadwal ulangnya baru ada di C13. Untuk sementara, sesi yang selesai kembali ke Beranda.

`test/sesi_test.dart` memainkan 2.2 dan 2.3 dari Beranda sampai selesai, dan mencocokkan setiap layar yang belum dijawab dengan papan desainnya.
