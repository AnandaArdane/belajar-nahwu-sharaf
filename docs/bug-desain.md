# Bug desain

Perbedaan yang disengaja antara aplikasi dan desain.

| Layar | Masalah di desain | Perbaikan di aplikasi |
| --- | --- | --- |
| Semua layar dengan alif kecil, misalnya ٱلْإِنسَـٰنَ | Ditulis tanpa garis sambung (tatweel), berbeda dari teks Tanzil 1.1 | Teksnya mengikuti Tanzil, jadi katanya sedikit lebih lebar |
| FiilJelas3, kata bertanwin dhammah di tengah kalimat, misalnya سَلَـٰمٌ | Memakai Readex Pro, jadi tanwinnya tampak seperti dhammah biasa | Kata itu memakai Baloo Bhaijaan 2, seperti di kartu. Sisa barisnya bergeser beberapa piksel |
| Tooltip istilah, kalau istilahnya di baris kedua atau seterusnya | Kotaknya tetap di atas seluruh kalimat, jadi panahnya tidak menyambung dan menutupi baris di atasnya | Kotaknya tepat di atas baris yang diketuk. Kalau di atas tidak muat, kotaknya di bawah baris itu |
| Cek paham, penjelasan yang keliru, misalnya "Di awal نَعْبُدُ tidak ada ال." disusul "ٱلْحَمْدُ diawali ال" | Dua kata Arab yang hanya dipisah titik bertukar tempat, jadi kalimatnya terbaca salah | `Kalimat` menjaga urutannya. Ini berlaku di semua layar yang memakainya |
| CekFiil dan CekHuruf, pilihan ٱلْقَلَمِ | Bentuk ini tidak pernah berdiri sendiri di al-Quran, selalu didahului و atau ب | Contoh uji memakai ٱلْبَيْتِ. Soalnya tidak tergambar di papan, jadi tidak ada beda di gambar |
| Buru dan JawabBuru | Nama surah ditulis Al-Fatihah, sedangkan papan lain memakai al-Fatihah | Memakai al-Fatihah dari `data/materi/surah.json` |
| Main dan Jalur, menu bawah | Kosakata membuka layar yang belum dibuat | Menu hanya menampilkan halaman yang sudah ada. Gambar acuannya tetap dicocokkan dengan keempatnya |
| Main dan Selesai | Kata yang menyala berurutan dari awal surah, padahal pelajarannya tidak berurutan seperti itu | Kata menyala menurut pelajaran yang lulus, lihat `docs/beranda.md` |
| Jalur | Sesi yang sudah selesai tidak bisa dibuka lagi | Bisa diketuk untuk mengulang. Tampilannya sama |
| P11Pasang, "Saya belum yakin" setelah memilih arti | Yang dibuka kata pertama yang belum terpasang, bukan pasangan arti yang dipilih | Yang dibuka pasangan arti yang dipilih |
| Penutup dan PenutupLulus | ٱلْحَمْدُ dan ٱلرَّحْمَـٰنِ tidak ditanyakan dan ditulis "dipelajari nanti", padahal keduanya diajarkan di 1.4. Arti لِلَّهِ ditulis "milik Allah" | Keduanya ikut ditanyakan, jadi semua kata kuning dan kalimatnya menyesuaikan. Artinya "bagi Allah", sesuai terjemahan. Papannya tetap dicocokkan dengan isi aslinya |
| Main, bagian Ulang | Tidak ada jalan dari Beranda ke layar Ulang | Bagian Ulang bisa diketuk, dan tombolnya menjadi "Mulai ulangan" setelah latihan hari ini selesai. Tampilannya sama |
| Latihan, kartu "Buru isim bertanda" | Latar biru خُسْرٍ lebih kecil dari katanya, jadi dhammah dan tanwinnya putih di atas kuning dan sulit terbaca | Latar birunya menutupi semua harakatnya. Letak dan ukuran hurufnya sama |
| Latihan, kartu "Buru isim bertanda" | Meminta Baloo Bhaijaan 2 tanpa memuatnya, jadi yang tampil Readex Pro | Memakai Readex Pro, sesuai gambarnya |
| Tashrif, sesudah dijawab keliru | Penjelasannya tetap "Bentuk ini ada di al-Fatihah ayat 5", padahal bentuk yang tampil adalah pilihan yang keliru, dan jawabannya tidak disebut | Penjelasannya menyebut jawabannya dulu, lalu letak ayatnya |
