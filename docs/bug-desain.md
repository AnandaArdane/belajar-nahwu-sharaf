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
| Sumber | Font untuk tanda baca al-Quran belum tercantum, karena dipilih setelah papannya dibuat | Ada baris untuk Noto Sans Arabic. Papannya tetap dicocokkan tanpa baris itu |
| Main dan Jalur, menu bawah | Kosakata membuka layar yang belum dibuat | Menu hanya menampilkan halaman yang sudah ada. Gambar acuannya tetap dicocokkan dengan keempatnya |
| Main dan Selesai | Kata yang menyala berurutan dari awal surah, padahal pelajarannya tidak berurutan seperti itu | Kata menyala menurut pelajaran yang lulus, lihat `docs/beranda.md` |
| Jalur | Sesi yang sudah selesai tidak bisa dibuka lagi | Bisa diketuk untuk mengulang. Tampilannya sama |
| P11Pasang, "Saya belum yakin" setelah memilih arti | Yang dibuka kata pertama yang belum terpasang, bukan pasangan arti yang dipilih | Yang dibuka pasangan arti yang dipilih |
| Penutup dan PenutupLulus | ٱلْحَمْدُ dan ٱلرَّحْمَـٰنِ tidak ditanyakan dan ditulis "dipelajari nanti", padahal keduanya diajarkan di 1.4. Arti لِلَّهِ ditulis "milik Allah" | Keduanya ikut ditanyakan, jadi semua kata kuning dan kalimatnya menyesuaikan. Artinya "bagi Allah", sesuai terjemahan. Papannya tetap dicocokkan dengan isi aslinya |
| Main, bagian Ulang | Tidak ada jalan dari Beranda ke layar Ulang | Bagian Ulang bisa diketuk, dan tombolnya menjadi "Mulai ulangan" setelah latihan hari ini selesai. Tampilannya sama |
| UlangKosong, kalau sesi berikutnya baru terbuka besok | "Kamu bisa langsung belajar hal baru" dan "Lanjut belajar", padahal hari ini tidak ada sesi baru | Kalimatnya mengajak latihan dan tombolnya "Latihan lagi". Di hari lain tetap seperti di desain |
| Tashrif, sesudah dijawab keliru | Penjelasannya tetap "Bentuk ini ada di al-Fatihah ayat 5", padahal bentuk yang tampil adalah pilihan yang keliru, dan jawabannya tidak disebut | Penjelasannya menyebut jawabannya dulu, lalu letak ayatnya |
| BaruJelas | Tidak ada tombol kembali di langkah ketiga | Ada, seperti di papan penjelasan lain |
| Penjelasan jawaban dan keterangan kata di Ayat, kalau memuat istilah seperti isim atau tanwin | Istilahnya tulisan biasa, padahal di penjelasan pelajaran bisa diketuk | Istilahnya bergaris titik dan bisa diketuk, dengan gaya yang sama. Di latar ungu garisnya kuning. Papannya tetap dicocokkan tanpa tautan |
| Baris daftar berlabel "Baru" yang tidak muat, misalnya "dhammah, bunyi u" di 1.2 | Aturannya label di kanan keterangan, tetapi kata Arabnya jadi turun ke baris bawah | Label pindah ke bawah keterangan, jadi kata Arabnya tetap di kanan |
| Kenapa, kata berharakat akhir kasrah, misalnya خُسْرٍ | Kasrah di bawah huruf berekor menimpa nama surah di bawahnya | Nama surahnya turun 16 piksel kalau yang ditanyakan kasrah. Papannya berisi dhammah, jadi gambarnya sama |
| Latihan dan LatTahap3, daftar terkunci | Kenapa harakatnya ditulis "Tahap 6", padahal dipakai mulai 5.3 | Ditulis "Tahap 5" dan berada di atas Kembar beda. Ukuran dan gayanya sama. Papannya tetap dicocokkan dengan Tahap 6 |
