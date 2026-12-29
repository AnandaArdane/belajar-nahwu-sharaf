# Rilis APK

`.github/workflows/apk.yml` membuat APK di setiap PR dan setiap kali `main` berubah. Di `main`, perubahan yang hanya menyentuh dokumen, `alat/`, `desain/`, atau `test/` dilewati.

| Rilis | Isi |
| --- | --- |
| [`terbaru`](https://github.com/AnandaArdane/belajar-nahwu-sharaf/releases/tag/terbaru) | APK dari `main` yang paling baru. Selalu ditimpa. Berisi juga [versi development](#versi-development). |
| `v0.1.0`, `v0.2.0`, dan seterusnya | Dibuat sekali saat `version` di `pubspec.yaml` naik. Tidak pernah ditimpa. |
| `uji-pr-26` dan seterusnya | APK dari PR yang belum digabung, untuk dicoba di ponsel. Ditimpa kalau dibuat lagi. |

Untuk membuat rilis bernomor (titik uji A7, B10, dan E15), naikkan `version` di `pubspec.yaml` lewat PR, misalnya dari `0.1.0+1` ke `0.2.0+1`. Angka setelah `+` tidak dipakai. Semua rilis ditandai prarilis sampai R5.

Untuk membuat APK uji dari PR, jalankan workflow APK dengan nomor PR-nya:

```sh
gh api -X POST repos/AnandaArdane/belajar-nahwu-sharaf/actions/workflows/apk.yml/dispatches \
  -f ref=main -f 'inputs[pr]=26'
```

PR itu digabungkan dulu dengan `main` di mesin GitHub, tanpa mengubah `main`. PR dari fork ditolak.

## Versi development

`belajar-nahwu-sharaf-dev.apk` di rilis `terbaru` dipakai Nan untuk meninjau isi pelajaran. [Unduh langsung](https://github.com/AnandaArdane/belajar-nahwu-sharaf/releases/download/terbaru/belajar-nahwu-sharaf-dev.apk).

- Semua pelajaran yang berkasnya sudah ada bisa langsung dibuka dari Jalur, tanpa batas satu sesi baru sehari dan tanpa menyelesaikan yang sebelumnya. Jalur menampilkan sesi semua tahap. Di dalam sesi, cek pahamnya tetap berlaku.
- Sesi selalu dibuka dari halaman judul, juga kalau yang tersisa hanya latihannya. Versi biasa langsung melanjutkan ke ringkasan.
- Namanya "Nahwu Dev" dan id-nya berakhiran `.dev`, jadi terpasang di samping versi biasa dan kemajuannya terpisah.
- Dibuat dari kode yang sama dengan `--dart-define=VERSI_DEV=true`. Di laptop: `flutter run --dart-define=VERSI_DEV=true`.

## Nomor build

Nomor build adalah jumlah commit di `main`, jadi selalu naik. APK dari PR memakai jumlah commit `main` saat itu. Karena itu riwayat `main` tidak boleh ditulis ulang.

## Kunci

- Kunci disimpan di GitHub Secrets dengan nama `KUNCI_APK`. Isinya satu baris: kata sandi, titik dua, lalu keystore PKCS12 dalam base64. Nan memegang salinannya.
- `android/sidik-kunci.txt` adalah sidik SHA-256 sertifikatnya. Isinya bukan rahasia. APK yang sidiknya berbeda ditolak, supaya kunci tidak berganti tanpa sengaja.
- Kunci tidak boleh diganti. Android menolak memasang APK di atas versi lama kalau kuncinya berbeda.
- Tanpa kunci, misalnya di laptop atau PR dari fork, APK memakai kunci debug dan tidak dirilis.
