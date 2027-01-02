import assert from 'node:assert/strict';
import { test } from 'node:test';
import { periksaJalur, periksaKurikulum, periksaMateri, periksaPelajaran, periksaPenutup, periksaPilihan, periksaSemua } from './periksa.mjs';
import { tolakAkar } from './akar.mjs';
import { Konteks } from './konteks.mjs';
import { DITANYA, LATIHAN, periksaBabak } from './soal.mjs';
import { bacaFolder, bacaJson, bacaRujukan, kataDi, penuhi, penuhiPilihan } from './rujukan.mjs';
import { pecahBentuk } from './tashrif.mjs';

const r = bacaRujukan();
const salin = (o) => structuredClone(o);
const pelajaran = bacaFolder('data/pelajaran/');
const berkas = {
  2.2: pelajaran['2.2.json'],
  2.3: pelajaran['2.3.json'],
  1.1: bacaJson('data/pelajaran/1.1.json'),
  penutup: bacaJson('alat/pelajaran/uji/tahap-1.json'),
};

// Semua syarat dianggap sudah diajarkan, untuk aturan yang baru berlaku di tahap berikutnya.
const semuaSyarat = salin(r.syarat);
for (const s of Object.values(semuaSyarat.syarat)) s.pelajaran = '1.1';

/** Mengubah satu hal di berkas yang lulus, lalu memastikan masalah yang dimaksud ditemukan. */
function ditolak(nama, ubah, pesan, rujukan = r) {
  const p = salin(berkas[nama]);
  ubah(p);
  const masalah = (nama === 'penutup' ? periksaPenutup : periksaPelajaran)(p, rujukan);
  assert.ok(masalah.some((m) => pesan.test(m)), `${pesan} tidak ada di:\n${masalah.join('\n') || '(lulus)'}`);
}

test('semua berkas yang tersimpan lulus', () => {
  assert.deepEqual(periksaSemua(r, pelajaran, bacaFolder('data/penutup/')), []);
});

test('pelajaran 1.1 dan penutup Tahap 1 dari contoh isi B2 bisa ditulis dengan format ini', () => {
  assert.deepEqual(periksaPelajaran(berkas['1.1'], r), []);
  assert.deepEqual(periksaPenutup(berkas.penutup, r), []);
});

test('semua kata Tahap 1 bisa dipasangkan tepat sekali', () => {
  const p = bacaJson('alat/pelajaran/uji/pasang-tahap-1.json');
  // Berkas ini hanya daftar latihan, jadi diperiksa seperti di akhir Tahap 1.
  const c = new Konteks(r, '1.10');
  p.latihan.forEach((b, i) => periksaBabak(c, b, `latihan[${i}]`, LATIHAN));
  assert.deepEqual(c.masalah, []);
  const dipakai = p.latihan[0].soal.flatMap((s) => s.arti).sort();
  assert.deepEqual(dipakai, bacaJson('data/kosakata/tahap-1.json').kata.map((k) => k.id).sort());
  assert.equal(dipakai.length, 40);
});

test('contoh harus sama persis dengan ayatnya', () => {
  const visual = (p) => p.langkah[0].visual.kata;
  ditolak('2.2', (p) => { visual(p).lokasi = '106:3:3'; }, /tidak sama dengan 106:3:3/);
  ditolak('2.2', (p) => { visual(p).lokasi = '106:9:1'; }, /lokasi 106:9:1 tidak ada/);
  ditolak('2.2', (p) => { p.langkah[1].visual.baris[0].kata.teks = 'ٱلْإِنسَٰنَ'; }, /tidak sama dengan 55:3:2/);
  ditolak('2.2', (p) => { p.langkah[1].visual.baris[1].kata.teks = r.kata.get('1:1:4').teks.normalize('NFC'); }, /urutan harakat/);
  ditolak('2.2', (p) => { visual(p).bagian = ['ٱل', 'ْبَيْتِ']; }, /memisahkan harakat/);
  ditolak('2.2', (p) => { visual(p).bagian = ['ٱلْ', 'بَيْت']; }, /tidak menyusun kata/);
  ditolak('2.3', (p) => { p.latihan[1].soal[0].ayat[1].kata.pop(); }, /katanya tidak sama dengan 103:2/);
  ditolak('2.2', (p) => { p.langkah[2].isi = 'Pada أَلْقُ, alif dan lam asli.'; }, /أَلْقُ tidak ada di data/);
});

test('kata dari ayat yang memuat kosakata baru harus menyebutnya', () => {
  const uji = (ubah, id = '1.2') => {
    const p = salin(pelajaran[`${id}.json`]);
    ubah(p);
    return periksaPelajaran(p, r).join('\n');
  };
  const nas = (p) => p.langkah[2].visual.baris[1].kata;
  assert.match(uji((p) => { delete nas(p).dari; }), /memuat kosakata baru, isi dari: \["nas"\]/);
  assert.equal(uji((p) => { nas(p).dari = []; }), '');
  assert.match(uji((p) => { nas(p).dari = ['min']; }), /\.dari: \S+ tidak ada di \S+$/);
  assert.match(uji((p) => { nas(p).dari = ['tidakada']; }), /kosakata tidakada tidak ada/);
  assert.match(uji((p) => { p.langkah[0].visual.baris[0].kata.dari = ['min']; }), /dari tidak dikenal/);
  assert.match(uji((p) => { p.ringkasan.selain.kata.dari = ['min']; }), /dari tidak dikenal/);
});

test('penjelasan singkat perlu gambaran dan tiga poin', () => {
  ditolak('2.2', (p) => { delete p.gambaran; }, /gambaran belum diisi/);
  ditolak('2.2', (p) => { p.gambaran = 'Kata '.repeat(26); }, /gambaran: 130 huruf, batasnya 125/);
  ditolak('2.2', (p) => { p.gambaran = 'Mengenali {isim|isim}.'; }, /tidak bisa diketuk di sini/);
  ditolak('2.2', (p) => { p.poin.pop(); }, /poin: harus berupa daftar berisi 3/);
  ditolak('2.2', (p) => { p.poin[1] = 'a'.repeat(36); }, /poin\[1\]: 36 huruf, batasnya 35/);
  ditolak('2.2', (p) => { p.kata = { kosakata: 'tidakada' }; }, /kosakata tidakada tidak ada/);
});

test('teori berisi arti, ciri-ciri, lebih dalam, dan coba sendiri', () => {
  const uji = (id, ubah, pesan) => {
    const p = salin(pelajaran[`${id}.json`]);
    ubah(p.teori, p);
    const masalah = periksaPelajaran(p, r);
    assert.ok(masalah.some((m) => pesan.test(m)), `${pesan} tidak ada di:\n${masalah.join('\n') || '(lulus)'}`);
  };
  uji('2.4', (_, p) => { delete p.teori; }, /teori belum diisi/);
  uji('2.4', (t) => { t.arti.kartu[0].kata.teks = 'رَسُول'; }, /arti\.kartu\[0\]\.kata/);
  uji('2.4', (t) => { t.arti.kartu[0].arti = 'a'.repeat(76); }, /76 huruf, batasnya 75/);
  uji('2.4', (t) => { delete t.ciri.grup[0].baris[0].kata; }, /ciri\.grup\[0\]\.baris\[0\]: kata belum diisi/);
  uji('2.4', (t) => { t.ciri.grup[0].baris.push(salin(t.ciri.grup[0].baris[0])); }, /5 ciri, paling banyak 4/);
  uji('2.4', (t) => { t.ciri.awas = t.ciri.awas.replace('{tanwin|tanwin}', 'tanwin'); }, /ciri\.awas/);
  uji('2.4', (t) => { t.dalam.rujukan = ' '; }, /rujukan: belum diisi/);
  uji('2.4', (t) => { t.coba.jenis = 'gambar'; }, /gambar tidak dikenal/);
  uji('2.4', (t) => { delete t.coba.ronde[1].salah; }, /ronde\[1\]: salah belum diisi/);
  uji('1.5', (t) => { t.coba.ronde[0].ubin.pop(); }, /berisi 5, barisnya tidak penuh/);
  uji('1.5', (t) => { t.coba.ronde[0].ubin[1] = salin(t.coba.ronde[0].ubin[0]); }, /ada pilihan yang sama/);
  uji('1.5', (t) => { t.coba.ronde[0].benar = [0, 1, 2, 3, 4, 5]; }, /semua pilihannya benar/);
  // Kunci tanwin dicocokkan dengan ayatnya.
  uji('2.3', (t) => { t.coba.ronde[0].benar.pop(); }, /tidak cocok dengan \S+ menurut data/);
});

test('uraian menjelaskan dulu sebelum tabel, dan contohnya dari ayat atau bentuk yang terdaftar', () => {
  const uji = (ubah, pesan) => {
    const p = salin(pelajaran['2.10.json']);
    ubah(p.teori.uraian, p.teori);
    assert.match(periksaPelajaran(p, r).join('\n'), pesan);
  };
  const nomor = (jenis) => pelajaran['2.10.json'].teori.uraian.findIndex((u) => u.jenis === jenis);
  uji((_, t) => { delete t.uraian; }, /uraian belum diisi/);
  uji((u) => { u[0].jenis = 'cerita'; }, /cerita tidak dikenal/);
  uji((u) => { u.splice(nomor('dasar'), 2); }, /tabel harus didahului penjelasannya/);
  uji((u) => { u.pop(); }, /keliru belum ada/);
  uji((u) => { u[nomor('tabel')].grup[0].baris[0].kata = { bentuk: 'كِتَابُهَ' }; }, /belum ada di bentuk\.json/);
  uji((u) => { u[nomor('bedah')].baris[0].kata = { lokasi: '1:1:1', teks: 'بِسْمِ' }; }, /bukan bagian dari 109:6/);
  // Bentuk contoh tidak boleh dipakai sebagai kata dari ayat.
  uji((_, t) => { t.arti.kartu[0].kata = { bentuk: 'كِتَابِي' }; }, /cuma boleh di uraian/);
});

test('contoh kurikulum yang ejaannya berbeda ditolak', () => {
  const k = salin(r.kurikulum);
  k.pelajaran[0].contoh[0].teks = 'ٱلْكِتَٰبُ';
  assert.match(periksaKurikulum({ ...r, kurikulum: k })[0], /1\.1.*tidak sama dengan 2:2:2/);
});

test('soal hanya memakai materi yang sudah diajarkan', () => {
  // Syarat
  ditolak('2.2', (p) => { p.cek.syarat = 'tanwin'; }, /syarat tanwin baru diajarkan di 2\.3/);
  ditolak('2.3', (p) => { p.latihan[1].syarat.push('jenis=fiil'); }, /syarat jenis=fiil baru diajarkan di 3\.1/);
  // Istilah, dengan ejaan apostrof mana pun
  ditolak('2.2', (p) => { p.cek.tanya = 'Mana yang nakirah?'; }, /“Nakirah” baru diajarkan di 2\.4/);
  ditolak('2.3', (p) => { p.latihan[0].soal[0].alasan = 'Ini fi’il.'; }, /baru diajarkan di 3\.1/);
  ditolak('2.3', (p) => { p.latihan[0].soal[0].alasan = "Ini fa'il."; }, /baru diajarkan di 6\.4/);
  // Kosakata: soal, pengecoh, gabungan kata, dan pasangan
  ditolak('1.1', (p) => { p.cek.soal[0].pilihan[0] = 'ard'; }, /kata ard baru diajarkan di 1\.4/);
  ditolak('1.1', (p) => { p.cek.soal[0].pilihan[0] = { teks: 'dari hati', dari: ['min', 'qalb'], alasan: 'x' }; }, /kata min baru/);
  ditolak('1.1', (p) => { p.latihan[0].soal[0].arti[0] = 'min'; }, /kata min baru diajarkan di 1\.2/);
});

test('istilah yang belum sampai hanya boleh muncul sebagai tautan di penjelasan', () => {
  ditolak('2.3', (p) => { p.ringkasan.nanti = 'Tanda lain datang dari huruf jar.'; }, /baru diajarkan di 4\.2/);
  ditolak('2.3', (p) => { p.latihan[0].petunjuk = 'Cari {hurufjar|huruf jar}.'; }, /tidak bisa diketuk di sini/);
  const p = salin(berkas['2.3']);
  p.latihan[0].soal[0].alasan = 'Diawali ال, seperti isim setelah {hurufjar|huruf jar}.';
  assert.deepEqual(periksaPelajaran(p, r), []);
  const kosong = salin(r.istilah);
  delete kosong.istilah.munada.arti;
  delete kosong.istilah.munada.contoh;
  ditolak('2.2', (p) => { p.langkah[0].isi = 'Lihat {munada|munada}.'; }, /belum punya ringkasan/, { ...r, istilah: kosong });
  ditolak('2.2', (p) => { p.langkah[0].isi = 'Lihat {isim|isim.'; }, /tidak berpasangan/);
});

test('istilah Arab di penjelasan bisa diketuk di sebutan pertamanya', () => {
  const isi = (teks) => (p) => { p.langkah[0].isi = teks; };
  ditolak('2.3', isi('Kata ini isim.'), /“Isim” harus bisa diketuk di sebutan pertamanya, tulis \{isim\|isim\}/);
  ditolak('2.3', isi('Kata isim ini {isim|isim}.'), /“Isim” harus bisa diketuk/);
  ditolak('2.3', (p) => { p.ringkasan.isi = 'Kata bertanda sukun.'; }, /“Sukun” harus bisa diketuk/);
  const benar = salin(berkas['2.3']);
  isi('{isim|Isim} yang satu dan isim yang lain.')(benar);
  // Di penjelasan jawaban, aplikasi yang memasang tautannya.
  benar.latihan[0].soal[0].alasan = 'Kata ini isim.';
  assert.deepEqual(periksaPelajaran(benar, r), []);
  // Istilah yang sudah diajarkan tetapi belum punya ringkasan, di mana pun tulisannya.
  const istilah = salin(r.istilah);
  delete istilah.istilah.tanwin.arti;
  delete istilah.istilah.tanwin.contoh;
  ditolak('2.3', () => {}, /istilah “Tanwin” belum punya ringkasan/, { ...r, istilah });
});

test('kunci jawaban dicocokkan dengan data', () => {
  ditolak('2.2', (p) => { p.cek.soal[0].jawab = 0; }, /نَعْبُدُ tidak memenuhi al/);
  ditolak('2.2', (p) => { p.cek.soal[0].pilihan[0] = { lokasi: '1:4:3', teks: r.kata.get('1:4:3').teks }; }, /juga memenuhi al/);
  ditolak('2.2', (p) => { p.cek.soal[0].pilihan[0] = { lokasi: '1:1:2', teks: r.kata.get('1:1:2').teks }; }, /meragukan untuk al/);
  ditolak('2.2', (p) => { delete p.cek.syarat; p.cek.rujukan = 'x'; }, /harus memakai syarat/);
  ditolak('2.3', (p) => { delete p.cek.syarat; }, /syarat atau rujukan/);
  ditolak('2.3', (p) => { p.latihan[0].soal[3].jawab = { 2: 'tanwin' }; }, /menurut data: tidak ada/);
  ditolak('2.3', (p) => { p.latihan[0].soal[0].jawab = { 1: 'al' }; }, /bagian 1 tidak memuat al/);
  ditolak('2.3', (p) => { p.latihan[1].soal[0].jawab.pop(); }, /menurut data: 103:1:1, 103:2:2, 103:2:4/);
  ditolak('1.1', (p) => { p.cek.soal[0].jawab = 0; }, /jawabannya bukan arti kitab/);
  ditolak('penutup', (p) => { p.latihan[0].soal[1].jawab = 0; }, /tidak ada di \S+$/);
  ditolak('penutup', (p) => { p.latihan[0].soal[0].pilihan[1].kutipan = 'dengan nama Allah'; }, /kutipan .* tidak ada di arti 1:1/);
  ditolak('penutup', (p) => { p.latihan[0].soal[3].nyala = '1:4:1'; }, /nyala 1:4:1 tidak ada/);
});

test('hasil penutup dicocokkan dengan ayat, terjemahan, dan latihannya', () => {
  const ayat = (p) => p.hasil.ayat;
  ditolak('penutup', (p) => { ayat(p)[0].tandai = [0, 1, 2, 3]; }, /hasil\.ayat\[0\]: tandai menurut latihannya: 0, 1, 3/);
  ditolak('penutup', (p) => { p.latihan[0].soal.pop(); p.latihan[0].soal.splice(1, 1); }, /hasil\.ayat\[2\]: tandai menurut latihannya: tidak ada/);
  ditolak('penutup', (p) => { ayat(p)[1].arti = r.arti['1:2'].arti; }, /arti 1:2 tidak sama dengan terjemahannya/);
  ditolak('penutup', (p) => { ayat(p)[0].kata.pop(); }, /katanya tidak sama dengan 1:1/);
  ditolak('penutup', (p) => { ayat(p)[0].lokasi = '1:1:1-4'; }, /harus satu ayat utuh/);
  ditolak('penutup', (p) => { p.judul = 'a'.repeat(32); }, /batasnya 31/);
  // Penutup tahap lain dengan jenis latihan lain cukup berkasnya.
  const buru = salin(berkas['2.3'].latihan[1]);
  const { ayat: sumber, jawab } = buru.soal[0];
  const p = {
    format: 1,
    tahap: 2,
    judul: 'al-\'Ashr ayat 1 dan 2',
    latihan: [buru],
    hasil: {
      isi: 'Bagian kuning isim yang kamu temukan.',
      ayat: sumber.map((a) => ({
        ...a,
        tandai: a.kata.flatMap((_, n) => (jawab.includes(`${a.lokasi}:${n + 1}`) ? [n] : [])),
        arti: r.arti[a.lokasi].arti.replace(/\[\d+\]/g, ''),
      })),
    },
  };
  assert.deepEqual(periksaPenutup(p, r), []);
});

test('berburu di ayat', () => {
  ditolak('2.3', (p) => { p.latihan[1].syarat = ['al', 'jenis=huruf']; }, /jenis kata yang sama/, { ...r, syarat: semuaSyarat });
  ditolak('2.3', (p) => { p.latihan[1].syarat = ['jenis=huruf']; }, /وَٱلْعَصْرِ \(103:1:1\) memuat huruf yang menempel/, { ...r, syarat: semuaSyarat });
  const tanpaJenis = salin(semuaSyarat);
  delete tanpaJenis.syarat.al.berarti;
  ditolak('2.3', (p) => { p.latihan[1].syarat = ['al']; }, /belum punya `berarti`/, { ...r, syarat: tanpaJenis });
  // Papan BuruHuruf di desain bisa ditulis dengan format ini, mulai pelajaran 4.3.
  const huruf = new Konteks(r, '4.3');
  periksaBabak(huruf, bacaJson('test/data/latihan/buru-huruf-desain.json').latihan[0], 'buru', LATIHAN);
  assert.deepEqual(huruf.masalah, []);
  const arti = (nilai) => (p) => { p.latihan[1].soal[0].arti = nilai; };
  ditolak('2.3', arti({ ayat: '1:6', teks: 'Tunjukilah kami jalan yang lurus,' }), /bukan arti ayat di soal ini/);
  ditolak('2.3', arti({ ayat: '103:1', teks: 'Demi waktu' }), /tidak sama dengan terjemahannya/);
  ditolak('2.3', arti({ ayat: '103:1' }), /teks belum diisi/);
  const benar = salin(berkas['2.3']);
  arti({ ayat: '103:1', teks: r.arti['103:1'].arti })(benar);
  assert.deepEqual(periksaPelajaran(benar, r), []);
});

test('pilah kata', () => {
  const contoh = bacaJson('alat/pelajaran/uji/pilah-fatihah.json');
  const periksa = (ubah = () => {}, sampai = contoh.id) => {
    const b = salin(contoh.latihan[0]);
    ubah(b.soal);
    const c = new Konteks(r, sampai);
    periksaBabak(c, b, 'pilah', LATIHAN);
    return c.masalah.join('\n');
  };
  const kata = (lokasi, bagian, nyala) => ({ lokasi, teks: r.kata.get(lokasi).teks, bagian, tandai: [nyala] });
  assert.equal(periksa(), '');
  assert.match(periksa(undefined, '3.9'), /syarat jenis=huruf baru diajarkan di 4\.1/);
  assert.match(periksa((s) => { s[0].jawab = 'isim'; }), /نَعْبُدُ menurut data: fiil/);
  assert.match(periksa((s) => { s[0].jawab = 'harf'; }), /harus salah satu dari isim, fiil, huruf/);
  assert.match(periksa((s) => { s[2].kata.tandai = [1]; }), /menurut data: isim/);
  assert.match(periksa((s) => { delete s[2].kata.tandai; }), /tandai harus menunjuk satu bagian/);
  // Tanpa dipotong, وَإِيَّاكَ punya dua jawaban.
  assert.match(periksa((s) => { s[2].kata = { lokasi: '1:5:3', teks: s[2].kata.teks }; }), /berisi huruf dan isim, potong/);
  const [al, hamd] = r.potongan.get('1:2:1').map((p) => p.teks);
  assert.match(periksa((s) => { s[1].kata = kata('1:2:1', [al, hamd], 0); }), /menurut data: tidak bisa ditanyakan/);
  assert.equal(periksa((s) => { s[1].kata = kata('1:2:1', [al, hamd], 1); }), '');
  assert.match(periksa((s) => { s[1].kata = kata('1:2:1', [al + hamd.slice(0, 2), hamd.slice(2)], 0); }), /tidak dipotong di batas katanya/);
});

test('detektif akar', () => {
  const contoh = bacaJson('alat/pelajaran/uji/akar.json').latihan[0];
  const periksa = (ubah = () => {}, sampai = '4.9') => {
    const c = new Konteks(r, sampai);
    const b = salin(contoh);
    ubah(b.soal[0], b);
    periksaBabak(c, b, 'akar', LATIHAN);
    return c.masalah.join('\n');
  };
  assert.equal(periksa(), '');
  assert.match(periksa(undefined, '4.8'), /baru diajarkan di 4\.9/);
  assert.match(periksa((s) => { s.huruf.pop(); }), /hurufnya menurut data: \["ا","ل","ع","ل","م","ي","ن"\]/);
  assert.match(periksa((s) => { s.akar = 'ع م ل'; }), /akarnya menurut data: ع ل م/);
  assert.match(periksa((s) => { s.seakar = 853; }), /menurut data: 854/);
  assert.match(periksa((s) => { s.kata.bagian = ['ٱلْ', 'عَـٰلَمِينَ']; }), /hanya berisi lokasi dan teks/);
  assert.match(periksa((_, b) => { b.penjelasan = 'Kata seakar muncul {seakar} kali.'; }), /harus menyebut \{akar\}/);
  assert.match(periksa((_, b) => { b.penjelasan += 'a'.repeat(60); }), /batasnya 120/);

  const tolak = (lokasi) => tolakAkar(r.kata.get(lokasi), r);
  assert.equal(tolak('1:2:4'), null); // ٱلْعَـٰلَمِينَ
  assert.match(tolak('1:5:1'), /satu akar yang jelas/); // إِيَّاكَ
  assert.match(tolak('2:34:8'), /satu akar yang jelas/); // إِبْلِيسَ, tanpa akar di sumber
  assert.match(tolak('78:1:1'), /satu akar yang jelas/); // عَمَّ, dua inti
  assert.match(tolak('114:4:3'), /akarnya 4 huruf/); // ٱلْوَسْوَاسِ
  assert.match(tolak('2:30:4'), /diperselisihkan/); // لِلْمَلَـٰٓئِكَةِ
  assert.match(tolak('1:2:2'), /nama/); // لِلَّهِ
  assert.match(tolak('1:1:1'), /bisa berubah/); // بِسْمِ
  assert.match(tolak('1:2:3'), /tidak tampak semuanya/); // رَبِّ
  assert.match(tolak('110:1:3'), /tidak punya huruf tambahan/); // نَصْرُ
});

test('kenapa harakatnya begitu', () => {
  const contoh = bacaJson('alat/pelajaran/uji/kenapa.json').latihan[0];
  const periksa = (ubah = () => {}, { sampai = '6.10', n = 0 } = {}) => {
    const c = new Konteks(r, sampai);
    const b = salin(contoh);
    ubah(b.soal[n], b);
    periksaBabak(c, b, 'kenapa', LATIHAN);
    return c.masalah.join('\n');
  };
  assert.equal(periksa(), '');
  assert.match(periksa(undefined, { sampai: '6.4' }), /kedudukan=naibul-fail baru diajarkan di 6\.8/);
  assert.match(periksa((s) => { s.jawab = 0; }), /tidak memenuhi kedudukan=mubtada[^]*juga memenuhi kedudukan=fail/);
  // Nama sementara di 5.3 dan nama aslinya di 6.4 sama-sama benar.
  assert.match(periksa((s) => { s.pilihan[0] = 'kedudukan=pelaku'; }), /juga memenuhi kedudukan=pelaku/);
  assert.match(periksa((s) => { s.pilihan[0] = 'al'; }), /al bukan kedudukan/);
  assert.match(periksa((s) => { s.pilihan.pop(); }), /berisi 3/);
  assert.match(periksa((s) => { s.alasan = 'Karena {kata} pelakunya.'; }), /alasan: harus menyebut .+, kata yang menentukan i'rabnya/);
  assert.match(periksa((_, b) => { b.judul = 'Kenapa begitu?'; }), /harus menyebut \{harakat\}/);
  assert.match(periksa((s) => { s.ayat = { lokasi: '110:1:1-2', kata: s.ayat.kata.slice(0, 2) }; }), /tidak ada di potongan ayatnya/);
  // Yang ditandai harus harakat akhir isimnya, bukan kata gantinya.
  assert.match(periksa((s) => { delete s.kata.bagian; delete s.kata.tandai; }), /tandai satu bagian/);
  assert.match(periksa((s) => { s.kata.tandai = [0]; }), /bukan akhir isimnya/);
  assert.match(periksa((s) => { s.kata.tandai = [2]; }, { n: 3 }), /كَ bukan akhir isimnya/);
  assert.match(periksa((s) => { s.kata.bagian = [s.kata.teks]; s.kata.tandai = [0]; }), /harus memuat satu harakat/);
  // ٱلْفَتْحُ ma'thuf, jadi tidak ada di hasil saringan.
  assert.equal(r.irab.get('110:1:5'), undefined);
  assert.match(periksa((s) => { s.kata = { lokasi: '110:1:5', teks: r.kata.get('110:1:5').teks }; }), /tidak lolos saringan/);
  assert.deepEqual(DITANYA.kenapa(contoh.soal[0]), ['110:1:3']);
});

test('bedah ayat', () => {
  const contoh = bacaJson('data/pelajaran/11.5.json').latihan.find((l) => l.jenis === 'bedah');
  const periksa = (ubah = () => {}, { sampai = '11.5' } = {}) => {
    const c = new Konteks(r, sampai);
    const b = salin(contoh);
    ubah(b.soal[0].kata, b.soal[0], b);
    periksaBabak(c, b, 'bedah', LATIHAN);
    return c.masalah.join('\n');
  };
  assert.equal(periksa(), '');
  assert.match(periksa(undefined, { sampai: '6.5' }), /kedudukan=maful-bih baru diajarkan di 6\.6/);
  // Kedudukan, i'rab, tanda, jenis, dan 'amilnya dari data.
  assert.match(periksa((k) => { k[1].jawab = 0; }), /juga memenuhi kedudukan=mudhaf-ilaih/);
  assert.match(periksa((k) => { k[0].irab = 'nashab'; }), /irab: menurut data: jar/);
  assert.match(periksa((k) => { k[0].tanda = 'fathah'; }), /tanda: menurut data: kasrah/);
  assert.match(periksa((k) => { k[0].jenis = 'Huruf'; }), /jenis: \S+ isim/);
  assert.match(periksa((k) => { k[0].jenis = 'Isim, karena diawali ال'; }), /tidak diawali ال/);
  assert.match(periksa((k) => { k[0].amil.kata = { lokasi: '113:4:1', teks: k[0].amil.kata.teks }; }), /'amilnya menurut data: \S+ \(113:4:1:2\)/);
  assert.match(periksa((k) => { k[2].amil.kata = k[1].amil.kata; }), /'amilnya menurut data: \S+ \(113:4:4:1\)/);
  assert.match(periksa((k) => { k[1].amil.nama = 'Huruf jar'; }), /'amilnya bukan huruf menurut data/);
  // Contohnya sekedudukan, dari ayat lain yang disebut.
  assert.match(periksa((k) => { k[1].mirip = k[0].mirip; }), /majrur, sedangkan \S+ mudhaf-ilaih/);
  assert.match(periksa((k) => { k[2].mirip.kata = { lokasi: '113:4:2', teks: k[1].amil.kata.teks }; }), /harus dari ayat lain/);
  assert.match(periksa((k) => { k[2].mirip.teks = 'Ayat 5: dari kejahatan'; }), /bukan ayat 5/);
  assert.match(periksa((k) => { delete k[0].keliru[1]; }), /keliru: 1 belum diisi/);
  // Semua kata di ayatnya ditanyakan atau disebut.
  assert.match(periksa((k) => { k.pop(); }), /lain: 113:4:5 belum diisi/);
  assert.match(periksa((k) => { k.push(k[0]); }), /ditanyakan dua kali/);
  assert.match(periksa((_, s) => { s.lain['113:4:4'] = 'Isim'; }), /huruf menurut data/);
  assert.match(periksa((_, s) => { s.arti.teks = 'dan dari'; }), /tidak sama dengan terjemahannya/);
  assert.match(periksa((_, s) => { s.rujukan = ["I'rab al-Qur'an"]; }), /berakhir dengan tautannya/);
  assert.match(periksa((_, s, b) => { b.pilihan[0].teks = 'Mubtada'; }), /Mubtada bukan nama kedudukan=majrur/);
  assert.match(periksa((_, s, b) => { b.pilihan[0].syarat = 'al'; }), /al bukan kedudukan/);
  assert.deepEqual(DITANYA.bedah(contoh.soal[0]), ['113:4:2', '113:4:3', '113:4:5']);
});

test('kembar beda', () => {
  const contoh = bacaJson('alat/pelajaran/uji/kembar.json').latihan[0];
  const kata = (lokasi) => ({ lokasi, teks: r.kata.get(lokasi).teks });
  const periksa = (ubah = () => {}, sampai = '6.7') => {
    const c = new Konteks(r, sampai);
    const b = salin(contoh);
    ubah(b.soal[0], b);
    periksaBabak(c, b, 'kembar', LATIHAN);
    return c.masalah.join('\n');
  };
  assert.equal(periksa(), '');
  assert.match(periksa(undefined, '6.6'), /bina=majhul baru diajarkan di 6\.7/);
  assert.match(periksa((s) => { s.jawab = 0; }), /tidak memenuhi bina=majhul[^]*juga memenuhi bina=majhul/);
  assert.match(periksa((s) => { s.pilihan[0] = kata('96:2:1'); }), /berbeda di hal lain/);
  assert.match(periksa((s) => { s.pilihan.push(s.pilihan[0]); }), /berisi 2/);
  assert.match(periksa((_, b) => { b.judul = 'Mana yang benar?'; }), /harus menyebut \{syarat\}/);
  assert.match(periksa((_, b) => { b.syarat = 'waktu=madhi'; }), /belum bisa dipakai di kembar/);
  assert.match(periksa((_, b) => { b.soal = b.soal.filter((s) => s.jawab === 1); }), /selalu di tempat yang sama/);
  // Kedua katanya ma'lum, tetapi sumber menandai yang kedua majhul.
  assert.match(periksa((s) => { s.pilihan = [kata('3:157:7'), kata('23:35:4')]; }), /meragukan untuk bina=majhul/);
  assert.deepEqual(DITANYA.kembar(contoh.soal[0]), ['112:3:4']);
});

test("ma'lum dan majhul", () => {
  const majhul = (l) => penuhi('bina=majhul', r.kata.get(l), r);
  const malum = (l) => penuhi('bina=malum', r.kata.get(l), r);
  // زُلْزِلَتِ, يُولَدْ, قِيلَ, وَسِيقَ, ٱبْتُلِىَ, يُذْكَرِ
  for (const l of ['99:1:2', '112:3:4', '77:48:2', '39:73:1', '33:11:2', '6:121:5']) assert.deepEqual([majhul(l), malum(l)], [true, false], l);
  // خَلَقَ, يُكَذِّبُ, مُتُّمْ, يُقَٰتِلُونَ
  for (const l of ['96:2:1', '107:1:3', '3:157:7', '4:76:3']) assert.deepEqual([majhul(l), malum(l)], [false, true], l);
  // Label yang keliru: مِتُّمْ, فَكِيدُونِى, تُكَذِّبُوا۟, يُعْرَضُ, يُحْمَىٰ. Tulisannya tidak membedakan: يُلْقُونَ.
  for (const l of ['23:35:4', '11:55:3', '29:18:2', '46:34:2', '9:35:2', '26:223:1']) assert.deepEqual([majhul(l), malum(l)], [null, null], l);
  // Amr bukan majhul, dan isim bukan keduanya.
  assert.deepEqual([majhul('96:1:1'), malum('96:1:1')], [false, null]);
  assert.deepEqual([majhul('96:2:2'), malum('96:2:2')], [false, false]);
});

test('syarat kedudukan dan kaidahnya', () => {
  const ubah = (f) => {
    const x = { ...r, syarat: salin(r.syarat) };
    f(x.syarat.syarat['kedudukan=fail']);
    return periksaMateri(x).join('\n');
  };
  assert.equal(ubah(() => {}), '');
  assert.match(ubah((s) => { s.kedudukan = 'hal'; }), /hal tidak ada di data/);
  assert.match(ubah((s) => { s.kaidah.teks = 'ٱلْفَاعِلُ'; }), /tanpa harakat/);
  assert.match(ubah((s) => { delete s.kaidah.rujukan; }), /rujukan belum diisi/);
});

test('pengecoh yang artinya juga benar ditolak', () => {
  const soal = (p) => p.latihan[0].soal[1];
  ditolak('penutup', (p) => { soal(p).pilihan[0] = { teks: 'Maha Penyayang', alasan: 'x' }; }, /juga arti yang benar/);
  ditolak('1.1', (p) => { p.cek.soal[2].pilihan[1] = { teks: 'ujian', alasan: 'x' }; }, /“ujian” juga arti yang benar/);
});

test('teks yang terlalu panjang ditolak, termasuk setelah isiannya terisi', () => {
  ditolak('2.2', (p) => { p.langkah[0].isi = 'a '.repeat(81); }, /162 huruf, batasnya 160/);
  ditolak('2.2', (p) => { p.cek.benar = `{kunci} ${'a'.repeat(115)}`; }, /penjelasannya \d+ huruf, batasnya 120/);
  ditolak('1.1', (p) => { p.cek.soal[2].pilihan[1].teks = 'tuduhan yang sama sekali palsu'; }, /batasnya 25/);
});

test('bentuk berkas yang salah ditolak', () => {
  ditolak('2.2', (p) => { p.format = 2; }, /format 2 tidak dikenal/);
  ditolak('2.2', (p) => { p.id = '2.99'; }, /tidak ada di kurikulum/);
  ditolak('2.2', (p) => { p.judul = 'Lain'; }, /berbeda dari kurikulum/);
  ditolak('2.2', (p) => { p.warna = 'merah'; }, /merah tidak dikenal/);
  ditolak('2.2', (p) => { p.lankah = []; }, /lankah tidak dikenal/);
  ditolak('2.2', (p) => { delete p.langkah; }, /langkah belum diisi/);
  ditolak('2.2', (p) => { p.langkah[0].visual.jenis = 'video'; }, /jenis video belum terdaftar/);
  ditolak('2.2', (p) => { p.cek.jenis = 'toString'; }, /jenis toString belum terdaftar/);
  ditolak('2.2', (p) => { p.cek.soal.pop(); }, /minimal 5/);
  ditolak('2.2', (p) => { p.cek.soal[1].id = 'cek-1'; }, /id cek-1 sudah dipakai/);
  ditolak('2.2', (p) => { p.cek.soal[1].jawab = 4; }, /tidak menunjuk pilihan/);
  ditolak('2.2', (p) => { p.cek.benar = '{kuncinya} benar.'; }, /isian \{kuncinya\} tidak dikenal/);
  assert.match(periksaSemua(r, { '9.json': berkas['2.2'] }, {})[0], /namanya harus sama dengan id/);
});

test('berkas yang bidangnya hilang atau salah jenis dilaporkan, tidak membuat pemeriksa berhenti', () => {
  // Menghapus dan mengganti setiap nilai di keempat berkas, satu per satu.
  const jalur = (o, awal = []) =>
    o && typeof o === 'object' ? Object.keys(o).flatMap((k) => [[...awal, k], ...jalur(o[k], [...awal, k])]) : [];
  for (const [nama, asli] of Object.entries(berkas)) {
    const periksa = nama === 'penutup' ? periksaPenutup : periksaPelajaran;
    for (const j of jalur(asli)) {
      for (const nilai of [undefined, null, 7, {}]) {
        const p = salin(asli);
        const induk = j.slice(0, -1).reduce((o, k) => o[k], p);
        if (nilai === undefined) delete induk[j.at(-1)];
        else induk[j.at(-1)] = nilai;
        const masalah = periksa(p, r);
        // Kosong atau angka tidak pernah benar, kecuali nomor tahap.
        if ((nilai === null || nilai === 7) && j.join() !== 'tahap') {
          assert.ok(masalah.length, `${nama} ${j.join('.')} = ${nilai} lulus`);
        }
      }
    }
  }
});

test('istilah dan syarat dicocokkan dengan kurikulum', () => {
  const ubah = (bidang, f) => {
    const x = salin(r[bidang]);
    f(x[bidang]);
    return periksaMateri({ ...r, [bidang]: x }).join('\n');
  };
  assert.match(ubah('istilah', (i) => { i.isim.pelajaran = '3.1'; }), /di kurikulum diajarkan di 2\.1/);
  assert.match(ubah('istilah', (i) => { delete i.isim.contoh; }), /contoh belum diisi/);
  assert.match(ubah('bentuk', (b) => { b['كِتَابِي'] = ''; }), /rujukannya belum diisi/);
  assert.match(ubah('syarat', (s) => { s.al.pelajaran = '12.1'; }), /tidak ada di kurikulum/);
});

test('syarat dibaca dari tabel kata', () => {
  const uji = (syarat, lokasi) => penuhi(syarat, r.kata.get(lokasi), r);
  assert.equal(uji('al', '96:4:3'), true); // بِٱلْقَلَمِ
  assert.equal(uji('al', '7:117:5'), false); // أَلْقِ
  assert.equal(uji('al', '1:2:2'), null); // لِلَّهِ
  assert.equal(uji('al', '1:7:2'), null); // ٱلَّذِينَ
  assert.equal(uji('tanwin', '112:1:4'), true);
  assert.equal(uji('jenis=isim', '1:1:1'), true);
  assert.equal(uji('jenis=isim', '78:1:1'), null); // عَمَّ, huruf dan isim
  assert.equal(uji('waktu=amr', '7:117:5'), true);
  assert.equal(uji('waktu=amr', '1:1:1'), false);
  assert.equal(uji('jumlah=satu', '106:3:4'), null); // sumber tidak menyebut jumlahnya
});

test('jalur belajar dicocokkan dengan kurikulum dan berkas pelajaran', () => {
  const ubah = (f) => {
    const j = salin(r.jalur);
    const p = salin(pelajaran);
    f(j.tahap, p);
    return periksaJalur(j, p, r).join('\n');
  };
  assert.equal(ubah(() => {}), '');
  assert.match(ubah((t) => { t[0].sesi.pop(); }), /pelajarannya harus 1\.1/);
  assert.match(ubah((t) => { t[1].sesi.reverse(); }), /pelajarannya harus 2\.1/);
  assert.match(ubah((t) => { t.splice(1, 1); }), /nomornya harus 2/);
  assert.match(ubah((t) => { t[1].nama = 'Mengenal huruf'; }), /berbeda dari kurikulum/);
  assert.match(ubah((t) => { t.length = 1; }), /pelajaran 2\.2 tidak ada di jalur/);
  assert.match(ubah((_, p) => { p['2.3.json'].latihan = []; }), /2\.3 menutup sesi/);
  assert.match(ubah((_, p) => { p['2.2.json'].latihan = p['2.3.json'].latihan; }), /latihan 2\.2 tidak akan tampil/);
  assert.match(ubah((t) => { delete t[1].sesi[1].pendek; }), /pendek: belum ada/);
  assert.match(ubah((t) => { t[1].sesi[1].pendek = 'x'.repeat(26); }), /pendek/);
});

test('judul panjang perlu nama pendek', () => {
  const periksa = (id, f) => {
    const p = salin(pelajaran[`${id}.json`]);
    f(p);
    return periksaPelajaran(p, r).join('\n');
  };
  assert.equal(periksa('1.1', () => {}), '');
  assert.match(periksa('1.1', (p) => { delete p.pendek; }), /pendek/);
  assert.equal(periksa('1.4', (p) => { delete p.pendek; }), '');
});

test('pilihan latihan dicocokkan dengan latihan di pelajaran', () => {
  const ubah = (f) => {
    const l = salin(r.latihan);
    const p = salin(pelajaran);
    f(l.latihan, p['2.3.json'].latihan);
    return periksaPilihan(l, p, r).join('\n');
  };
  assert.equal(ubah(() => {}), '');
  assert.match(ubah((l) => { l.shift(); }), /ketuk-tanda di 2\.3 harus masuk satu pilihan, sekarang 0/);
  assert.match(ubah((l) => { l.push(l[0]); }), /sekarang 2/);
  // Tanpa `cari`, satu pilihan memuat semua warna. Pilihan buru lain jadi bentrok kalau tidak ikut dihapus.
  const satuBuru = (l) => { delete l[1].cari; l.splice(0, l.length, ...l.filter((p) => p === l[1] || p.jenis !== 'buru')); };
  assert.equal(ubah(satuBuru), '');
  assert.match(ubah((l) => { delete l[1].cari; }), /buru di 3\.1 harus masuk satu pilihan, sekarang 2/);
  assert.match(ubah((l) => { l[1].cari = 'huruf'; }), /buru di 2\.3 harus masuk satu pilihan/);
  assert.match(ubah((l) => { delete l[0].kartu; }), /harus punya kartu/);
  assert.match(ubah((l) => { l[0].tahap = 3; }), /tahapnya harus 2/);
  assert.match(ubah((l) => { l[0].kartu.kata[0].teks = 'ٱلْبَيْتُ'; }), /tidak sama dengan 106:3:4/);
  assert.match(ubah((l) => { l[0].kartu.gaya = 'hijau'; }), /hijau tidak dikenal/);
  assert.match(ubah((l) => { delete l[0].kartu.kata[0].tandai; }), /yang ditandai belum diisi/);
  assert.match(ubah((l) => { l.find((p) => p.kartu.gaya === 'pasangan').kartu.kata.pop(); }), /harus berupa daftar berisi 2/);
  assert.match(ubah((l) => { l.find((p) => p.jenis === 'akar').kartu.kata[0].tandai = [0, 1, 2]; }), /harus huruf akarnya, ع ل م/);
  // Dipakai lebih dulu dari tahapnya.
  assert.match(ubah((_, x) => { x.push({ jenis: 'tashrif' }); }), /Mesin tashrif: tahapnya harus 2/);
  assert.match(
    ubah((l, x) => { delete l.find((p) => p.jenis === 'tashrif').kartu; x.push({ jenis: 'tashrif' }); }),
    /Mesin tashrif: sudah dipakai di 2\.3/,
  );
});

test('kunci kata kerja di 1.5 cocok dengan jenis katanya di data', () => {
  for (const s of pelajaran['1.5.json'].cek.soal) {
    s.pilihan.forEach((p, i) => assert.equal(r.kata.get(p.lokasi).jenis, i === s.jawab ? 'fiil' : 'isim', `${s.id} ${p.teks}`));
  }
});

test('kunci kata yang seakar di 1.10 cocok dengan akarnya di data', () => {
  for (const s of pelajaran['1.10.json'].cek.soal) {
    s.pilihan.forEach((p, i) => assert.equal(r.kata.get(p.lokasi).akar === 'ع ل م', i === s.jawab, `${s.id} ${p.teks}`));
  }
});

test('kunci nakirah di 2.4 cocok dengan data, dan pengecohnya pasti tertentu', () => {
  for (const s of pelajaran['2.4.json'].cek.soal) {
    s.pilihan.forEach((p, i) => {
      const nakirah = r.kata.get(p.lokasi).bentuk.split(';').includes('tertentu=nakirah');
      const tertentu = ['DET', 'PN'].some((k) => r.kelas.get(p.lokasi).includes(k));
      assert.deepEqual([nakirah, tertentu], i === s.jawab ? [true, false] : [false, true], `${s.id} ${p.teks}`);
    });
  }
});

test('mesin tashrif', () => {
  const babak = bacaJson('test/data/latihan/tashrif-desain.json').latihan[0];
  const periksa = (ubah, sampai = '3.7') => {
    const b = salin(babak);
    ubah(b.soal[0], b);
    const c = new Konteks(r, sampai);
    periksaBabak(c, b, 'tashrif', LATIHAN);
    return c.masalah.join('\n');
  };
  const pilihan = (i, lokasi) => (s) => { s.pilihan[i] = { lokasi, teks: r.kata.get(lokasi).teks }; };
  // Papan Tashrif di desain bisa ditulis dengan format ini, mulai pelajaran 3.7.
  assert.equal(periksa(() => {}), '');
  assert.match(periksa(() => {}, '3.6'), /mudhari=kalian baru diajarkan di 3\.7/);
  assert.match(periksa((s) => { s.jawab = 0; }), /أَعْبُدُ tidak memenuhi mudhari=kami[^]*نَعْبُدُ juga memenuhi/);
  assert.match(periksa((s) => { s.syarat = 'waktu=mudhari'; }), /tidak menyebut pelaku/);
  assert.match(periksa((s) => { s.alasan = 'Awalan {awal}.'; }), /isian \{awal\} tidak dikenal/);
  assert.match(periksa(pilihan(0, '109:2:4')), /ada pilihan yang sama/);
  assert.match(periksa(pilihan(0, '1:5:4')), /akarnya ع و ن/);
  assert.match(periksa(pilihan(0, '109:4:3')), /bukan fi'il/);
  assert.match(periksa(pilihan(0, '109:4:5')), /bukan mudhari seperti kuncinya/);
  assert.match(periksa(pilihan(0, '43:45:13')), /majhul/);
  assert.match(periksa(pilihan(0, '6:56:5')), /karena nashab/);
  assert.match(periksa(pilihan(0, '10:18:1')), /menempel/); // وَيَعْبُدُونَ
  assert.match(periksa(pilihan(0, '39:3:11')), /menempel/); // نَعْبُدُهُمْ
  // تَعْبُدُ di 19:42 berarti "kamu", tetapi tulisannya sama dengan "dia perempuan".
  assert.match(periksa((s) => { pilihan(0, '19:42:6')(s); s.syarat = 'mudhari=dia-pr'; }), /juga bisa berarti “dia perempuan”/);
});

test('bentuk dipecah menjadi awalan dan akhiran', () => {
  const pecah = (lokasi) => {
    const { teks, akar } = r.kata.get(lokasi);
    return pecahBentuk(teks, akar);
  };
  assert.deepEqual(pecah('1:5:2'), { awalan: 'نَ', akhiran: 'ــُــ' });
  assert.deepEqual(pecah('109:2:4'), { awalan: 'تَ', akhiran: 'ـُونَ' });
  assert.deepEqual(pecah('95:4:2'), { awalan: '', akhiran: 'ـْـنَا' }); // خَلَقْنَا
  assert.equal(pecah('7:23:1'), null); // قَالَا
});

test('syarat isim Tahap 2 mengikuti potongan dan bentuk katanya', () => {
  const uji = (syarat, lokasi) => penuhi(syarat, r.kata.get(lokasi), r);
  for (const [syarat, ya, bukan, ragu] of [
    ['isim=muannats', ['24:35:19', '99:2:2'], ['68:37:3', '2:30:9'], []],
    ['isim=mutsanna', ['5:23:2', '90:8:4'], ['28:20:2', '55:2:2', '55:3:2', '107:3:5'], []],
    ['isim=jamak', ['109:1:3', '98:3:2'], ['5:23:2'], []],
    // Pada لَهُمْ, kata gantinya menempel di huruf jar.
    ['isim=dhamir', ['112:1:2', '1:5:1', '90:2:1'], ['112:1:3', '2:11:3', '2:30:3'], []],
    // Pada رَبِّ di 26:117, "ku" tidak ditulis. ك di مَـٰلِكِ bagian dari katanya.
    ['isim=milik', ['2:30:3', '80:35:1'], ['1:4:1', '114:3:1', '70:23:2', '1:7:4'], ['26:117:2']],
    ['isim=isyarah', ['106:3:3', '95:3:1', '98:7:6'], ['112:1:2', '106:3:4'], ['5:24:15']],
  ]) {
    for (const l of ya) assert.equal(uji(syarat, l), true, `${syarat} ${l}`);
    for (const l of bukan) assert.equal(uji(syarat, l), false, `${syarat} ${l}`);
    for (const l of ragu) assert.equal(uji(syarat, l), null, `${syarat} ${l}`);
  }
});

test('isim yang jumlahnya tidak disebut dan berakhiran seperti mutsanna memang untuk satu', () => {
  const mirip = /[َا\u0670]نِ?[\u064B-\u0652]?$|َيْنِ$/u;
  const lema = new Set();
  for (const k of r.kata.values()) {
    if (k.jenis !== 'isim' || /jumlah=/.test(k.bentuk) || !mirip.test(k.teks)) continue;
    const inti = r.potongan.get(k.lokasi).find((p) => p.peran === 'inti');
    if (inti.kelas === 'N' || inti.kelas === 'ADJ') lema.add(inti.lema);
  }
  // Pada setiap lema ini, -an bagian dari bentuk satunya. Lema baru perlu dibaca dulu.
  assert.deepEqual([...lema].filter((l) => !/ن$/u.test(l)), []);
});

test('pilihan cek boleh gabungan dua kata, hanya dengan rujukan', () => {
  const masalah = (ubah) => {
    const p = salin(pelajaran['2.12.json']);
    ubah(p.cek);
    return periksaPelajaran(p, r).join('\n');
  };
  const pilihan = (lokasi, teks) => (cek) => { cek.soal[0].pilihan[0] = { lokasi, teks }; };
  assert.equal(masalah(() => {}), '');
  assert.match(masalah(pilihan('1:4', 'مَـٰلِكِ يَوْمِ ٱلدِّينِ')), /paling banyak dua kata/);
  assert.match(masalah((cek) => { delete cek.rujukan; cek.syarat = 'tanwin'; }), /harus satu kata dari ayat/);
});

test('syarat fiil=tanda melihat tanda di katanya, dan pilihannya boleh dua kata', () => {
  const uji = (...lokasi) => {
    const kata = lokasi.map((l) => r.kata.get(l));
    assert.ok(kata.every(Boolean), lokasi.join());
    return penuhiPilihan('fiil=tanda', kata, r);
  };
  // سَيَصْلَىٰ, تَبَّتْ, قَدْ أَفْلَحَ, سَوْفَ تَعْلَمُونَ
  for (const l of [['111:3:1'], ['111:1:1'], ['91:9:1', '91:9:2'], ['102:3:2', '102:3:3']]) assert.equal(uji(...l), true, l.join());
  // سَلَـٰمٌ, خَلَقَ, ذَاتَ لَهَبٍ
  for (const l of [['97:5:1'], ['96:2:1'], ['111:3:3', '111:3:4']]) assert.equal(uji(...l), false, l.join());
  // Tandanya cuma di kata sebelumnya, atau ta'-nya dibaca -ti: أَفْلَحَ, وَأَخْرَجَتِ
  for (const l of [['91:9:2'], ['99:2:1']]) assert.equal(uji(...l), null, l.join());

  const masalah = (ubah) => {
    const p = salin(pelajaran['3.2.json']);
    ubah(p.cek);
    return periksaPelajaran(p, r).join('\n');
  };
  const pilihan = (lokasi, teks) => (cek) => { cek.soal[0].pilihan[0] = { lokasi, teks }; };
  assert.equal(masalah(() => {}), '');
  assert.match(masalah(pilihan('91:9:1-2', 'قَدْ أَفْلَحَ')), /قَدْ أَفْلَحَ juga memenuhi fiil=tanda/);
  assert.match(masalah(pilihan('91:9:1-3', 'قَدْ أَفْلَحَ مَن')), /paling banyak dua kata/);
});

test('syarat fiil=objek membedakan pelaku dan yang dikenai', () => {
  const uji = (l) => penuhi('fiil=objek', r.kata.get(l), r);
  // خَلَقَكُمْ, أَعْطَيْنَـٰكَ, خَلَقَنِى, أَخْلَدَهُۥ, ظَلَمُونَا, وَعَدَنَا
  for (const l of ['64:2:3', '108:1:2', '26:78:2', '104:3:4', '2:57:14', '33:22:8']) assert.equal(uji(l), true, l);
  // خَلَقْنَا, خَلَقْتُ, عَبَدتُّمْ, يَدْخُلُونَ, خَلَقَ, دِينُكُمْ
  for (const l of ['95:4:2', '51:56:2', '109:4:5', '110:2:3', '96:2:1', '109:6:2']) assert.equal(uji(l), false, l);
  // Ya' untuk aku tidak ditulis: يَهْدِينِ
  assert.equal(uji('26:78:4'), null);
});

test('syarat huruf= dibaca dari kelas potongannya, dan yang golongannya diragukan tidak dipakai', () => {
  const uji = (syarat, hasil, ...lokasi) => {
    for (const l of lokasi) assert.equal(penuhi(syarat, r.kata.get(l), r), hasil, `${syarat} ${l}`);
  };
  // بِٱلْقَلَمِ, لِرَبِّكَ, فِى, كَٱلْفَرَاشِ
  uji('huruf=jar', true, '96:4:3', '108:2:2', '114:5:3', '101:4:4');
  // كِتَـٰبٌ, لَآ
  uji('huruf=jar', false, '68:37:3', '109:2:1');
  // وَ untuk sumpah: وَٱلْعَصْرِ
  uji('huruf=jar', null, '103:1:1');
  uji('huruf=athaf', false, '103:1:1');
  // وَٱلْفَتْحُ, ثُمَّ, فَهَدَىٰ
  uji('huruf=athaf', true, '110:1:5', '95:5:1', '93:7:3');
  // فَصَلِّ memulai kalimat baru di sumber
  uji('huruf=athaf', null, '108:2:1');
  // هَلْ, أَلَمْ
  uji('huruf=istifham', true, '55:60:1', '105:1:1');
  uji('huruf=nafi', true, '112:3:1');
  // مَا وَدَّعَكَ dan مَا تَعْبُدُونَ
  const frasa = (...l) => penuhiPilihan('huruf=nafi', l.map((x) => r.kata.get(x)), r);
  assert.equal(frasa('93:3:1', '93:3:2'), true);
  assert.equal(frasa('109:2:3', '109:2:4'), false);
});

test('huruf jar yang diketuk harus dipotong tepat di batasnya', () => {
  const masalah = (ubah) => {
    const p = salin(pelajaran['4.2.json']);
    ubah(p.latihan[0].soal[0]);
    return periksaPelajaran(p, r).join('\n');
  };
  assert.equal(masalah(() => {}), '');
  assert.match(masalah((s) => { s.kata.bagian = ['بِٱلْ', 'قَلَمِ']; }), /bagian 0 tidak memuat huruf=jar/);
  assert.match(masalah((s) => { s.jawab = { 1: 'huruf=jar' }; }), /bagian 1 tidak memuat huruf=jar/);
  assert.match(masalah((s) => { s.jawab = {}; }), /tandanya menurut data: huruf=jar/);
});

test('tempelan di depan dan di belakang dihitung dari potongan katanya', () => {
  const uji = (syarat, hasil, ...lokasi) => {
    for (const l of lokasi) assert.equal(penuhi(syarat, r.kata.get(l), r), hasil, `${syarat} ${l}`);
  };
  // لِرَبِّكَ, وَوَجَدَكَ, فَعَدَلَكَ
  uji('belah=tiga', true, '108:2:2', '93:7:1', '82:7:4');
  // وَدَّعَكَ, وَجَدَ, لَكَ, فَسَيَكْفِيكَهُمُ
  uji('belah=tiga', false, '93:3:2', '28:23:5', '94:1:3', '2:137:15');
  // بِٱلْقَلَمِ bisa dihitung dua atau tiga, dan خَلَقْنَا memuat pelakunya
  uji('belah=tiga', null, '96:4:3', '95:4:2');
  uji('tempel=depan', true, '93:7:3', '110:1:5', '94:1:3');
  uji('tempel=depan', false, '28:23:5', '106:3:4', '93:3:2');
  uji('tempel=belakang', true, '93:3:3', '94:1:3', '2:2:5');
  // ذَٰلِكَ: kafnya bukan kata ganti
  uji('tempel=belakang', false, '2:2:1', '93:7:3');
  // خَلَقْنَا, رَبِّ yang berarti Tuhanku
  uji('tempel=belakang', null, '95:4:2', '20:25:2');
  uji('dhamir=huruf', true, '94:1:3', '2:2:5', '1:7:4', '94:2:2');
  // رَبُّكَ, وَدَّعَكَ, فِى, هُوَ
  uji('dhamir=huruf', false, '93:3:3', '93:3:2', '114:5:3', '112:1:2');
});

test('syarat isim=maushul dan isim=istifham membedakan مَا dan مَن menurut ayatnya', () => {
  const uji = (syarat, hasil, ...lokasi) => {
    for (const l of lokasi) assert.equal(penuhi(syarat, r.kata.get(l), r), hasil, `${syarat} ${l}`);
  };
  // ٱلَّذِى, مَا تَعْبُدُونَ, مَن زَكَّىٰهَا
  uji('isim=maushul', true, '107:1:2', '109:2:3', '91:9:3');
  // مَا وَدَّعَكَ, مَا ٱلْقَارِعَةُ, ذَٰلِكَ
  uji('isim=maushul', false, '93:3:1', '101:2:1', '2:2:1');
  // فَمَن يَعْمَلْ: siapa saja yang
  uji('isim=maushul', null, '99:7:1');
  uji('isim=istifham', true, '101:2:1', '105:1:3', '75:27:2', '6:22:8');
  // هَلْ dan أَلَمْ adalah huruf
  uji('isim=istifham', false, '55:60:1', '105:1:1', '109:2:3', '93:3:1', '99:7:1');
});

test('tempelan yang diketuk harus dipotong tepat di batasnya', () => {
  const ketuk = pelajaran['4.5.json'].latihan.findIndex((l) => l.jenis === 'ketuk-tanda');
  const masalah = (ubah) => {
    const p = salin(pelajaran['4.5.json']);
    ubah(p.latihan[ketuk].soal.find((s) => s.kata.lokasi === '2:137:15'));
    return periksaPelajaran(p, r).join('\n');
  };
  assert.equal(masalah(() => {}), '');
  // Dua huruf di depan harus satu bagian.
  assert.match(masalah((s) => { s.kata.bagian = ['فَ', 'سَيَكْفِي', 'كَهُمُ']; }), /bagian 0 tidak memuat tempel=depan/);
  assert.match(masalah((s) => { s.kata.bagian = ['فَسَ', 'يَكْفِيكَ', 'هُمُ']; }), /bagian 2 tidak memuat tempel=belakang/);
  assert.match(masalah((s) => { delete s.jawab[2]; }), /tandanya menurut data: tempel=depan, tempel=belakang/);
});

test('syarat akar= dan fiil=illat dibaca dari akar katanya', () => {
  const uji = (syarat, hasil, ...lokasi) => {
    for (const l of lokasi) assert.equal(penuhi(syarat, r.kata.get(l), r), hasil, `${syarat} ${l}`);
  };
  // نَعْبُدُ, عَـٰبِدُونَ
  uji('akar=abd', true, '1:5:2', '109:3:3');
  // بَعْدُ: hurufnya sama, urutannya berbeda
  uji('akar=abd', false, '95:7:3', '1:7:3');
  // قَالَ, يَلِدْ, ٱهْدِنَا, هُدًى: huruf 'illatnya berubah atau hilang
  uji('akar=illat', true, '2:30:2', '112:3:2', '1:6:1', '2:2:6');
  // يَعْلَمُ, ٱلْمَغْضُوبِ: ya' dan wawunya tambahan
  uji('akar=illat', false, '100:9:2', '1:7:6');
  // وَوَضَعَ fi'il, هُدًى isim
  uji('fiil=illat', true, '55:7:3', '53:2:5');
  uji('fiil=illat', false, '2:2:6', '55:7:2');

  const tanpaAkar = { ...r, syarat: salin(r.syarat) };
  delete tanpaAkar.syarat.syarat['akar=abd'].akar;
  assert.match(periksaMateri(tanpaAkar).join('\n'), /akar=abd.*akar/);
  tanpaAkar.syarat.syarat['akar=abd'].akar = 'ع ع ع';
  assert.match(periksaMateri(tanpaAkar).join('\n'), /akar ع ع ع tidak ada di data/);
});

test('syarat akhir=, isim=mabni, dan irab= hanya memakai kata yang jelas', () => {
  const uji = (syarat, hasil, ...lokasi) => {
    for (const l of lokasi) assert.equal(penuhi(syarat, r.kata.get(l), r), hasil, `${syarat} ${l}`);
  };
  // ٱلْمِسْكِينِ, يَوْمِ
  uji('akhir=kasrah', true, '107:3:5', '1:4:2');
  // ٱلْإِنسَـٰنَ, dan خَلَقَ yang bukan isim
  uji('akhir=kasrah', false, '96:2:2', '96:2:1');
  // رَبُّكَ: akhir isimnya bukan akhir tulisannya
  uji('akhir=kasrah', null, '93:3:3');

  // أَنَا۠, ٱلَّذِينَ, فَذَٰلِكَ, مَا untuk bertanya
  uji('isim=mabni', true, '109:4:2', '1:7:2', '107:2:1', '101:2:1');
  uji('isim=mabni', false, '96:2:2', '96:2:1', '109:3:3');
  // هَـٰذَانِ dan هَـٰذَٰنِ berubah menurut kalimatnya, أَىُّ mu'rab, رَبُّكَ berisi isim mu'rab dan kata ganti
  uji('isim=mabni', null, '22:19:1', '20:63:3', '6:19:2', '93:3:3');

  // نَصْرُ isim, نَعْبُدُ mudhari'
  uji('irab=rafa', true, '110:1:3', '1:5:2');
  uji('irab=rafa', false, '96:2:2', '112:3:2');
  uji('irab=jazm', true, '112:3:2');
  // خَلَقَ dan ٱلَّذِينَ mabni, jadi i'rabnya tidak ditanyakan
  uji('irab=rafa', null, '96:2:1', '1:7:2');
});

test('syarat akhir=fathah, isim=majrur, dan susunan=idhafah hanya memakai kata yang jelas', () => {
  const uji = (syarat, hasil, ...lokasi) => {
    for (const l of lokasi) assert.equal(penuhi(syarat, r.kata.get(l), r), hasil, `${syarat} ${l}`);
  };
  // مِيقَـٰتًا, حِجَارَةً
  uji('akhir=fathah', true, '78:17:5', '51:33:3');
  // كَانَ dan لِنُرْسِلَ bukan isim, وَأَقِيمُوا۟ dan عَلَيْهِمْ tidak berakhir fathah
  uji('akhir=fathah', false, '78:17:4', '51:33:1', '55:9:1', '51:33:2');
  // خَلَقَكَ diakhiri kata ganti berfathah, عَلَيْهِ kata ganti berkasrah
  uji('akhir=fathah', null, '82:7:2');
  uji('akhir=kasrah', null, '90:5:5');

  // عَلَقٍ, وَٱلتِّينِ, بِعَزِيزٍ
  uji('isim=majrur', true, '96:2:4', '95:1:1', '35:17:5');
  // نَصْرُ, خَلَقَ, أَنَا۠, dan ذَٰلِكَ yang tidak didahului huruf jar
  uji('isim=majrur', false, '110:1:3', '96:2:1', '109:4:2', '35:17:2');
  // ٱللَّهِ mudhaf ilaih, رَّاضِيَةٍ sifat, ٱلْأُولَىٰ dan ذَٰلِكَ setelah huruf jar, عَلَيْهِمْ
  uji('isim=majrur', null, '110:1:4', '101:7:4', '93:4:5', '100:7:3', '1:7:4');

  const frasa = (...l) => penuhiPilihan('susunan=idhafah', l.map((x) => r.kata.get(x)), r);
  assert.equal(frasa('110:1:3', '110:1:4'), true); // نَصْرُ ٱللَّهِ
  assert.equal(frasa('101:11:1', '101:11:2'), false); // نَارٌ حَامِيَةٌۢ
  assert.equal(frasa('1:6:2', '1:6:3'), false); // ٱلصِّرَٰطَ ٱلْمُسْتَقِيمَ
  assert.equal(frasa('96:2:3', '96:2:4'), false); // مِنْ عَلَقٍ
  assert.equal(frasa('95:3:2', '95:3:3'), null); // ٱلْبَلَدِ ٱلْأَمِينِ: sama-sama jar, tetapi sifat
  assert.equal(penuhi('susunan=idhafah', r.kata.get('110:1:3'), r), null);
});

test('syarat tanda=huruf, nashab=kasrah, dan isim=khamsah hanya memakai kata yang jelas', () => {
  const uji = (syarat, hasil, ...lokasi) => {
    for (const l of lokasi) assert.equal(penuhi(syarat, r.kata.get(l), r), hasil, `${syarat} ${l}`);
  };
  // رَجُلَانِ, عَيْنَيْنِ, يَدَآ, سَاهُونَ, ٱلْعَـٰلَمِينَ, أَبَاهُمْ
  uji('tanda=huruf', true, '5:23:2', '90:8:4', '111:1:2', '107:5:5', '1:2:4', '12:16:2');
  // ٱلَّذِينَ mabni, ٱلنَّاسُ, نَجْعَل
  uji('tanda=huruf', false, '107:5:1', '83:6:3', '90:8:2');
  // هَـٰذَانِ diperselisihkan
  uji('tanda=huruf', null, '22:19:1');
  // Jamak taksir yang berakhiran mirip
  for (const k of r.kata.values()) {
    if (/شَّيَـٰطِينَ$|مَسَـٰكِينَ$/u.test(k.teks)) assert.notEqual(penuhi('tanda=huruf', k, r), true, `${k.teks} ${k.lokasi}`);
  }

  // Alif untuk dua berarti rafa', sedangkan di asma' khamsah berarti nashab.
  uji('irab=rafa', true, '5:23:2', '111:1:2', '107:5:5', '12:94:5');
  uji('irab=rafa', false, '12:16:2', '90:8:4', '1:7:9', '103:3:5');
  uji('irab=nashab', true, '12:16:2', '90:8:4', '103:3:5');
  uji('irab=jar', true, '111:1:3', '18:82:4', '12:63:4', '113:4:3');

  // جَنَّـٰتُ, ٱلصَّـٰلِحَـٰتِ, ٱلسَّمَـٰوَٰتِ
  uji('isim=muannats-salim', true, '98:8:4', '103:3:5', '29:44:3');
  // وَٱلْأَرْضَ, ٱلْعُقَدِ
  uji('isim=muannats-salim', false, '29:44:4', '113:4:5');
  // أَصْوَٰتَكُمْ dan أَمْوَٰتٌۢ jamak taksir
  for (const l of ['49:2:6', '2:154:8']) assert.notEqual(penuhi('isim=muannats-salim', r.kata.get(l), r), true, l);

  const frasa = (...l) => penuhiPilihan('nashab=kasrah', l.map((x) => r.kata.get(x)), r);
  assert.equal(frasa('103:3:4', '103:3:5'), true); // وَعَمِلُوا۟ ٱلصَّـٰلِحَـٰتِ
  assert.equal(frasa('113:4:2', '113:4:3'), false); // شَرِّ ٱلنَّفَّـٰثَـٰتِ
  // Sumber mencatat ٱلسَّمَـٰوَٰتِ di 16:3 jar, padahal yang diciptakan.
  assert.equal(frasa('16:3:1', '16:3:2'), null);

  // أَبِى لَهَبٍ, أَخُوهُمْ, ذُو
  uji('isim=khamsah', true, '111:1:3', '26:106:4', '85:15:1');
  // أَبًا tidak digabung, أَبِى “ayahku”
  uji('isim=khamsah', null, '12:78:6', '28:25:8');
  // أَبَوَاهُ untuk dua, وَأُمِّهِۦ
  uji('isim=khamsah', false, '4:11:40', '80:35:1');
});

test('syarat isim=ghairu-munsharif, isim=taqdiri, dan tanda=taqdiri hanya memakai kata yang jelas', () => {
  const uji = (syarat, hasil, ...lokasi) => {
    for (const l of lokasi) assert.equal(penuhi(syarat, r.kata.get(l), r), hasil, `${syarat} ${r.kata.get(l).teks} ${l}`);
  };
  // فِرْعَوْنَ, إِبْرَٰهِيمَ, بِأَحْسَنَ, وَفَوَٰكِهَ jar dengan fathah. فِرْعَوْنُ dan إِبْرَٰهِيمَ di 11:75 dikenali dari ayat lain.
  uji('isim=ghairu-munsharif', true, '79:17:3', '87:19:2', '4:86:5', '77:42:1', '69:9:2', '11:75:2');
  // مُّحَمَّدٌ, نُوحٍ, لُوطٍ, ٱلْإِنسَـٰنَ, عَلَقٍ, ضَيْفِ, خَلَقَ
  uji('isim=ghairu-munsharif', false, '48:29:1', '26:105:3', '26:160:3', '96:2:2', '96:2:4', '15:51:3', '96:2:1');
  // ٱلْمَسَـٰجِدِ kembali kasrah, مَسَـٰجِدَ nashab, ثَمُودُ diperselisihkan, يَـٰمَرْيَمُ dipanggil
  uji('isim=ghairu-munsharif', null, '2:187:53', '2:114:5', '91:11:2', '19:27:6');
  // Jamak salim berakhir fathah, tetapi fathahnya bukan tanda.
  for (const k of r.kata.values()) {
    if (/\u0650ينَ$/u.test(k.teks)) assert.notEqual(penuhi('isim=ghairu-munsharif', k, r), true, `${k.teks} ${k.lokasi}`);
  }

  // مُوسَىٰ, ٱلْأَعْمَىٰ, ٱلدُّنْيَا, رَبِّىٓ, عِبَـٰدِى, ٱلْمُهْتَدِى
  for (const s of ['isim=taqdiri', 'tanda=taqdiri']) {
    uji(s, true, '2:54:3', '80:2:3', '79:38:3', '89:15:10', '89:29:3', '7:178:5');
    // ٱلدَّاعِىَ nashab, ٱلَّذِينَ dan هَـٰذَا mabni, أَبَاهُمْ, رَجُلَانِ, ٱلصَّـٰلِحَـٰتِ, فِرْعَوْنَ, نَارًا, غَوَىٰ madhi
    uji(s, false, '20:108:3', '1:7:2', '106:3:3', '12:16:2', '5:23:2', '103:3:5', '79:17:3', '111:3:2', '53:2:5');
    // ٱلدَّاعِ tanpa ya', dan يَـٰمُوسَىٰ dipanggil
    uji(s, null, '54:8:3', '20:17:4');
  }
  // يَرْضَىٰ mudhari', jadi bukan isim. يَخْشَىٰ di 87:10 tidak lolos saringan.
  uji('tanda=taqdiri', true, '92:21:2');
  uji('isim=taqdiri', false, '92:21:2');
  uji('tanda=taqdiri', null, '87:10:3');
});

test('syarat isim=naat, susunan=naat, dan tempat=jar hanya memakai kata yang jelas', () => {
  const uji = (syarat, hasil, ...lokasi) => {
    for (const l of lokasi) {
      const kata = kataDi(l, r);
      assert.equal(penuhiPilihan(syarat, kata, r), hasil, `${syarat} ${kata.map((k) => k.teks).join(' ')} ${l}`);
    }
  };
  // ٱلصِّرَٰطَ ٱلْمُسْتَقِيمَ, نَارٌ حَامِيَةٌ, سُرُرٌ مَّرْفُوعَةٌ, طَيْرًا أَبَابِيلَ, كَعَصْفٍ مَّأْكُولٍ
  uji('susunan=naat', true, '1:6:2-3', '101:11:1-2', '88:13:2-3', '105:3:3-4', '105:5:2-3');
  // Idhafah, fi'il, dan huruf jar. Di مَلِكِ ٱلنَّاسِ bunyi akhirnya sama.
  uji('susunan=naat', false, '114:2:1-2', '97:3:1-2', '96:2:1-2', '96:2:3-4');
  // سَمِيعٌۢ بَصِيرٌ dua sifat, أَحَدٌ di 112:1 bukan na'at
  uji('susunan=naat', null, '58:1:17-18', '112:1:3-4');
  uji('isim=naat', true, '78:2:3', '85:21:4', '105:3:4', '105:5:3');
  uji('isim=naat', false, '78:2:2', '85:21:2', '105:3:3', '105:1:7', '96:2:1');
  // ٱلْمُوقَدَةُ dipisahkan satu kata dari man'utnya, ٱلَّذِى bisa menjadi sifat
  uji('isim=naat', null, '104:6:3', '107:1:2');

  // لِرَبِّكَ, لَكُمْ, عَلَيْهِمْ, كَيْدَهُمْ, صِرَٰطَ ٱلَّذِينَ, رَبَّ هَـٰذَا, مِنَ ٱلَّذِينَ
  uji('tempat=jar', true, '108:2:2', '109:6:1', '105:3:2', '105:2:3', '1:7:1-2', '106:3:2-3', '90:17:3-4');
  // أَعْطَيْنَـٰكَ, ٱهْدِنَا, إِيَّاكَ, هُوَ, إِنَّهُۥ, serta عَلَقٍ dan نَصْرُ ٱللَّهِ yang mu'rab
  uji('tempat=jar', false, '108:1:2', '1:6:1', '1:5:1', '112:1:2', '110:3:5', '96:2:4', '110:1:3-4', '112:1:1-2');
  // Kata mabni sendirian belum jelas tempatnya, dan ٱللَّهِ ذَٰلِكَ bukan idhafah
  uji('tempat=jar', null, '1:7:2', '106:3:3', '59:13:7-8');
});

test('syarat susunan=ismiyyah, mubtada-khabar, khabar-dulu, dan isim=mubtada hanya memakai kata yang jelas', () => {
  const uji = (syarat, hasil, ...lokasi) => {
    for (const l of lokasi) {
      const kata = kataDi(l, r);
      assert.equal(penuhiPilihan(syarat, kata, r), hasil, `${syarat} ${kata.map((k) => k.teks).join(' ')} ${l}`);
    }
  };
  // ٱلْحَمْدُ لِلَّهِ, وَٱلشَّمْسُ تَجْرِى, هُوَ ٱللَّهُ, أَصْلُهَا ثَابِتٌ, وَيْلٌ لِّلْمُطَفِّفِينَ
  uji('susunan=ismiyyah', true, '1:2:1-2', '36:38:1-2', '112:1:2-3', '14:24:11-12', '83:1:1-2');
  // إِيَّاكَ نَعْبُدُ dan قَدْ أَفْلَحَ tetap fi'liyyah
  uji('susunan=ismiyyah', false, '1:5:1-2', '1:5:3-4', '91:9:1-2', '95:4:1-2', '96:2:1-2');
  // Idhafah dan na'at belum kalimat. Di وَلَهُ ٱلْحَمْدُ فِى, khabarnya di depan. فَلْيَأْتُوا۟ memulai kalimat baru.
  uji('susunan=ismiyyah', null, '97:3:1-2', '101:11:1-2', '30:18:2-3', '68:41:3-4');

  uji('susunan=mubtada-khabar', true, '4:128:16-17', '87:17:1-2', '112:1:2-3', '49:5:10-11');
  uji('susunan=mubtada-khabar', false, '1:6:2-3', '101:11:1-2', '97:3:1-2', '96:2:3-4', '99:2:1-2');
  uji('susunan=mubtada-khabar', null, '1:2:1-2', '36:38:1-2', '88:12:1-2');

  uji('susunan=khabar-dulu', true, '88:12:1-2', '90:20:1-2', '95:6:6-7', '58:4:24-25');
  uji('susunan=khabar-dulu', false, '1:2:1-2', '104:1:1-2', '36:38:1-2', '96:2:3-4', '101:11:1-2', '110:1:2-3');
  // Huruf jarnya milik kata sebelumnya, dan di 91:14 kata keduanya pelaku
  uji('susunan=khabar-dulu', null, '3:7:37-38', '67:6:3-4', '91:14:4-5');

  uji('isim=mubtada', true, '88:12:2', '2:10:3', '83:1:1', '97:3:1');
  uji('isim=mubtada', false, '88:12:1', '88:12:3', '2:10:2', '97:3:3', '96:2:1');
  // Kata ganti, dan دِينُكُمْ yang labelnya keliru di sumber
  uji('isim=mubtada', null, '112:1:2', '109:6:2');
});

test("syarat susunan=fail, isim=fail, susunan=maful-bih, dan isim=maful-bih hanya memakai kata yang jelas", () => {
  const uji = (syarat, hasil, ...lokasi) => {
    for (const l of lokasi) {
      const kata = kataDi(l, r);
      assert.equal(penuhiPilihan(syarat, kata, r), hasil, `${syarat} ${kata.map((k) => k.teks).join(' ')} ${l}`);
    }
  };
  // Yang dikenai, isim di depan fi'il, khabar, idhafah, na'at, dan majrur bukan fa'il
  uji('susunan=fail', true, '110:1:2-3', '97:4:1-2', '2:251:4-5', '102:1:1-2');
  uji('susunan=fail', false, '96:2:1-2', '36:38:1-2', '87:17:1-2', '97:3:1-2', '101:11:1-2', '96:2:3-4');
  // Fa'ilnya menempel di fi'il, tidak ditulis, atau tidak tepat sesudahnya
  uji('susunan=fail', null, '95:4:2-3', '103:3:4-5', '105:3:1-2', '1:5:1-2');
  uji('isim=fail', true, '110:1:3', '2:251:5', '2:124:4');
  uji('isim=fail', false, '96:2:2', '2:251:6', '91:11:3', '96:2:1', '105:3:4', '1:5:1');
  uji('isim=fail', null, '12:68:2', '97:4:3', '2:124:3');

  uji('susunan=maful-bih', true, '96:2:1-2', '1:5:1-2', '103:3:4-5', '107:7:1-2');
  uji('susunan=maful-bih', false, '110:1:2-3', '97:4:1-2', '87:17:1-2', '110:1:3-4', '96:2:3-4');
  // جَآءَنَا نَذِيرٌ: yang dikenai menempel di fi'ilnya
  uji('susunan=maful-bih', null, '67:9:4-5', '102:1:1-2', '105:3:1-2');
  uji('isim=maful-bih', true, '96:2:2', '103:3:5', '1:5:1', '35:28:10');
  uji('isim=maful-bih', false, '110:1:3', '2:124:4', '96:2:4', '96:2:1');
  uji('isim=maful-bih', null, '64:2:3', '2:124:3', '90:8:4');
});

test("syarat susunan=naibul-fail, susunan=khabar-kana, dan isim=khabar-kana hanya memakai kata yang jelas", () => {
  const uji = (syarat, hasil, ...lokasi) => {
    for (const l of lokasi) {
      const kata = kataDi(l, r);
      assert.equal(penuhiPilihan(syarat, kata, r), hasil, `${syarat} ${kata.map((k) => k.teks).join(' ')} ${l}`);
    }
  };
  uji('susunan=naibul-fail', true, '4:28:6-7', '99:1:2-3', '75:9:1-2', '89:8:3-4');
  uji('susunan=naibul-fail', false, '96:2:1-2', '99:2:1-2', '4:96:5-6', '87:17:1-2', '97:3:1-2', '96:2:3-4');
  // Na'ibul fa'ilnya tidak tepat sesudahnya, atau fi'ilnya ditempeli kata ganti
  uji('susunan=naibul-fail', null, '2:183:4-5', '102:2:2-3');
  // Na'ibul fa'il bukan fa'il
  uji('susunan=fail', false, '99:1:2-3', '4:28:6-7');
  // Isim kana bisa juga disebut fa'il, jadi tidak dipakai
  uji('susunan=fail', null, '4:96:5-6');

  uji('susunan=khabar-kana', true, '71:10:5-6', '78:20:3-4', '11:8:14-15');
  uji('susunan=khabar-kana', false, '4:96:5-6', '101:4:2-3', '99:1:2-3', '96:2:1-2', '87:17:1-2');
  uji('isim=khabar-kana', true, '112:4:4', '73:14:7', '78:20:4');
  uji('isim=khabar-kana', false, '112:4:5', '73:14:6', '78:20:2', '96:2:2', '112:4:2');
  uji('isim=khabar-kana', null, '12:31:27', '110:3:5');

  // Setiap na'ibul fa'il yang dipakai fi'ilnya terbukti majhul
  for (const i of r.irab.values()) {
    if (i.kedudukan !== 'naibul-fail') continue;
    const fiil = r.kata.get(i.pasangan.slice(0, i.pasangan.lastIndexOf(':')));
    const isim = r.kata.get(i.lokasi.slice(0, i.lokasi.lastIndexOf(':')));
    if (penuhi('bina=majhul', fiil, r) !== true) assert.equal(penuhiPilihan('susunan=naibul-fail', [fiil, isim], r), null, i.lokasi);
  }
});

test("syarat inna, dua maf'ul bih, dan ma'thuf hanya memakai kata yang jelas", () => {
  const uji = (syarat, hasil, ...lokasi) => {
    for (const l of lokasi) {
      const kata = kataDi(l, r);
      assert.equal(penuhiPilihan(syarat, kata, r), hasil, `${syarat} ${kata.map((k) => k.teks).join(' ')} ${l}`);
    }
  };
  uji('susunan=isim-inna', true, '103:2:1-2', '2:173:22-23', '42:17:9-10', '99:5:1-2', '2:251:22-23');
  // Sesudah إِنَّمَا tetap rafa', dan إِن yang berarti jika masuk ke fi'il
  uji('susunan=isim-inna', false, '49:10:1-2', '68:22:5-6', '4:96:5-6', '104:2:2-3', '96:2:3-4');
  // Isimnya di belakang
  uji('susunan=isim-inna', null, '75:17:1-2');
  uji('isim=isim-inna', true, '108:3:2', '103:2:2');
  uji('isim=isim-inna', false, '108:3:1', '108:3:3', '108:3:4', '49:10:2');
  uji('isim=isim-inna', null, '110:3:5');

  uji('susunan=dua-maful', true, '78:10:2-3', '78:11:2-3', '71:19:4-5', '41:50:14-15', '67:15:5-6');
  // Benda dan sifatnya, atau isim كَانَ dan khabarnya
  uji('susunan=dua-maful', false, '78:13:2-3', '4:96:6-7', '97:3:1-2', '91:11:1-2');
  // Yang pertama kata ganti yang menempel
  uji('susunan=dua-maful', null, '93:8:1-2');
  uji('isim=maful-kedua', true, '78:9:3', '78:10:3', '71:19:5');
  uji('isim=maful-kedua', false, '78:9:1', '78:9:2', '71:19:1');

  uji('susunan=athaf', true, '106:2:3-4', '97:4:2-3', '114:6:2-3', '78:15:3-4', '75:9:2-3');
  // Yang diikuti bukan kata tepat di depannya, jadi i'rabnya berbeda
  uji('susunan=athaf', false, '110:1:4-5', '73:13:3-4', '97:3:1-2', '87:17:1-2');
  uji('isim=mathuf', true, '97:4:3', '110:1:5', '95:1:2');
  // Wawu sumpah bukan huruf 'athaf
  uji('isim=mathuf', false, '95:1:1', '103:1:1', '110:1:4');
});

test("syarat mudhari' nashab, jazm, dan af'al khamsah hanya memakai kata yang lolos saringan", () => {
  const uji = (syarat, hasil, ...lokasi) => {
    for (const l of lokasi) {
      const kata = kataDi(l, r);
      assert.equal(penuhiPilihan(syarat, kata, r), hasil, `${syarat} ${kata.map((k) => k.teks).join(' ')} ${l}`);
    }
  };
  uji('fiil=nashab', true, '2:55:4-5', '20:33:1-2', '4:28:3-4', '51:33:1', '75:5:4', '2:24:5');
  // Rafa', jazm, madhi, amr, dan حَتَّىٰ sebelum isim
  uji('fiil=nashab', false, '1:5:1-2', '112:3:1-2', '110:1:2-3', '96:1:1', '97:5:3-4', '78:15:3');
  uji('fiil=jazm', true, '112:3:1-2', '93:9:3-4', '80:23:2-3', '106:3:1', '2:24:2-3');
  uji('fiil=jazm', false, '109:2:1-2', '100:9:1-2', '2:24:4-5', '78:15:1', '12:68:2');
  // Amr disebut jazm di al-Ajurrumiyyah
  uji('fiil=jazm', null, '96:1:1');
  // Kata yang membuatnya nashab atau jazm tidak ikut terlihat
  uji('fiil=nashab', null, '2:55:5-6');
  uji('fiil=jazm', null, '112:4:2-3');
  // Tidak lolos saringan, misalnya karena 'athaf
  uji('fiil=nashab', null, '20:118:7');

  uji('fiil=khamsah', true, '109:2:4', '55:6:3', '27:33:12', '2:24:3', '2:24:5', '106:3:1');
  // Bentuk lain, nun para perempuan, madhi, amr, dan jamak salim
  uji('fiil=khamsah', false, '1:5:2', '99:4:2', '2:233:2', '12:68:2', '96:19:4', '1:2:4');
  // Fi'il yang tidak lolos tetapi bentuknya af'al khamsah
  uji('fiil=khamsah', null, '61:8:2');
});

test('syarat kalimat syarat dan nun taukid hanya memakai kata yang jelas', () => {
  const uji = (syarat, hasil, ...lokasi) => {
    for (const l of lokasi) {
      const kata = kataDi(l, r);
      assert.equal(penuhiPilihan(syarat, kata, r), hasil, `${syarat} ${kata.map((k) => k.teks).join(' ')} ${l}`);
    }
  };
  uji('susunan=syarat', true, '99:7:1-2', '99:8:1-2', '47:7:4-5', '3:115:1-2', '65:2:25-26', '20:7:1-2');
  // إِذَا, لَوْ, jazm karena لَمْ, مَا yang berarti “apa yang”, dan rafa'
  uji('susunan=syarat', false, '110:1:1-2', '99:1:1-2', '102:5:2-3', '112:3:1-2', '109:2:3-4', '1:5:1-2', '2:55:4-5');
  // Syaratnya madhi, dan مَن yang fi'ilnya tidak lolos saringan
  uji('susunan=syarat', null, '17:7:1-2', '87:10:2-3');
  uji('fiil=syarat', true, '99:7:2', '99:7:6', '47:7:5', '47:7:7', '36:43:2', '36:43:3', '65:2:26', '65:2:28');
  uji('fiil=syarat', false, '112:3:2', '20:7:5', '110:1:2', '99:7:3', '36:43:9');
  // Ma'thuf ke jawab, amr, dan jawab perintah
  uji('fiil=syarat', null, '47:7:8', '2:284:14', '96:1:1', '40:60:4');

  uji('fiil=taukid', true, '104:4:2', '102:6:1', '102:7:2', '102:8:2', '96:15:5', '7:6:1', '38:88:1');
  uji('fiil=taukid', false, '2:233:2', '109:2:4', '84:14:2', '103:2:1', '112:4:2', '108:1:2', '1:5:4', '12:51:9');
  // Sumber tidak menandai nun taukidnya
  uji('fiil=taukid', null, '7:17:2');
  // Kurikulum menghitung 243 kata
  assert.equal([...r.kata.values()].filter((k) => penuhi('fiil=taukid', k, r)).length, 243);
});

test("syarat fiil=mutaaddi memakai objek yang disebut, dan lazim tidak pernah punya objek di data", () => {
  const uji = (hasil, ...lokasi) => {
    for (const l of lokasi) assert.equal(penuhi('fiil=mutaaddi', r.kata.get(l), r), hasil, l);
  };
  uji(true, '96:2:1', '64:2:3', '105:3:1', '94:1:2', '24:43:13');
  uji(false, '91:9:2', '99:6:2', '101:6:3', '82:1:3', '24:43:15', '96:2:2', '105:3:2');
  // Objeknya tidak disebut, kadang lazim, atau majhul
  uji(null, '96:1:5', '110:1:2', '88:17:6');

  const { lazim } = r.syarat.syarat['fiil=mutaaddi'];
  const dikenai = new Set([...r.irab.values()].filter((i) => i.kedudukan === 'maful-bih').map((i) => i.pasangan));
  const ada = new Set();
  for (const k of r.kata.values()) {
    for (const p of r.potongan.get(k.lokasi)) {
      if (p.jenis !== 'fiil' || !(lazim.includes(p.lema) || /wazan=7(;|$)/.test(p.bentuk))) continue;
      ada.add(p.lema);
      assert.ok(!dikenai.has(p.lokasi) && penuhi('fiil=objek', k, r) === false, `${k.teks} ${k.lokasi} punya objek`);
    }
  }
  for (const l of lazim) assert.ok(ada.has(l), `${l} tidak ada di data`);
});

test('kata yang menyala harus di potongan pertama ayatnya', () => {
  const p = salin(pelajaran['4.11.json']);
  const b = p.latihan.find((l) => l.jenis === 'arti-ayat');
  assert.deepEqual(periksaPelajaran(p, r), []);
  // Aplikasi hanya menampilkan potongan pertama, jadi ٱلضَّآلِّينَ di potongan kedua tidak tampak.
  b.ayat.push({ ...bacaFolder('data/penutup/')['tahap-4.json'].latihan.find((l) => l.jenis === 'arti-ayat').ayat.find((a) => a.lokasi === '1:7') });
  b.soal.at(-1).nyala = '1:7:9';
  assert.match(periksaPelajaran(p, r).join('\n'), /nyala 1:7:9 tidak ada di potongan pertama ayatnya/);
});

test('kata yang ditanyakan latihan pilah dan akar ikut dihitung', () => {
  const kata = { lokasi: '1:5:2' };
  for (const jenis of ['pilah', 'akar']) assert.deepEqual(DITANYA[jenis]({ kata }), ['1:5:2']);
});

test('syarat fiil=wazan dibaca dari sumber, dan kata yang nomornya lupa ditulis tidak dipakai', () => {
  const cek = (syarat, lokasi) => penuhi(syarat, r.kata.get(lokasi), r);
  assert.equal(cek('fiil=mazid', '99:2:1'), true); // وَأَخْرَجَتِ
  assert.equal(cek('fiil=mazid', '96:2:1'), false); // خَلَقَ
  assert.equal(cek('fiil=mazid', '110:1:3'), false); // نَصْرُ, isim
  assert.equal(cek('fiil=mazid', '114:5:2'), null); // يُوَسْوِسُ, akarnya empat huruf
  assert.equal(cek('fiil=wazan4', '99:2:1'), true);
  assert.equal(cek('fiil=wazan2', '99:2:1'), false);
  assert.equal(cek('fiil=wazan2', '55:2:1'), true); // عَلَّمَ
  // فَتَمَارَوْا۟ dan فَتَعَاطَىٰ wazan تَفَاعَلَ, tetapi sumbernya tidak menulis nomornya.
  assert.equal(cek('fiil=mazid', '54:36:4'), null);
  assert.equal(cek('fiil=wazan6', '54:29:3'), null);
});

test('golongan fi\'il dibaca dari akarnya, dan lafif tidak dipakai untuk menanyakan mitsal atau naqish', () => {
  const cek = (nama, lokasi) => penuhi(`fiil=${nama}`, r.kata.get(lokasi), r);
  assert.equal(cek('mitsal', '112:3:2'), true); // يَلِدْ, wawunya tidak tampak
  assert.equal(cek('ajwaf', '112:1:1'), true); // قُلْ
  assert.equal(cek('naqish', '1:6:1'), true); // ٱهْدِنَا
  assert.equal(cek('mudhaaf', '95:5:2'), true); // رَدَدْنَـٰهُ
  assert.equal(cek('mudhaaf', '55:2:1'), false); // عَلَّمَ, tasydidnya dari wazan
  for (const nama of ['ajwaf', 'mahmuz']) assert.equal(cek(nama, '110:1:2'), true); // جَآءَ
  assert.equal(cek('lafif', '2:201:12'), true); // وَقِنَا
  for (const nama of ['mitsal', 'naqish']) assert.equal(cek(nama, '2:201:12'), null);
  assert.equal(cek('mitsal', '108:2:3'), false); // وَٱنْحَرْ, wawunya berarti dan
  assert.equal(cek('ajwaf', '95:8:1'), null); // أَلَيْسَ
  assert.equal(cek('naqish', '93:1:1'), false); // وَٱلضُّحَىٰ, isim
  assert.equal(cek('mahmuz', '114:5:2'), null); // يُوَسْوِسُ, akarnya empat huruf
});

test('nama wazan harus pola ف ع ل dan punya rujukan', () => {
  const dengan = (wazan) => periksaMateri({ ...r, bentuk: { ...r.bentuk, wazan } });
  assert.deepEqual(dengan({ 'أَفْعَلَ': "Syadza al-'Arf" }), []);
  assert.ok(dengan({ 'أَخْرَجَ': "Syadza al-'Arf" }).some((m) => /bukan pola/.test(m)));
  assert.ok(dengan({ 'أَفْعَلَ': '' }).some((m) => /rujukannya belum diisi/.test(m)));
});

test('kartu dan istilah memakai bentuk kitab hanya kalau alasannya ditulis di tanpaAyat', () => {
  assert.deepEqual(periksaPelajaran(pelajaran['10.5.json'], r), []);
  const tanpa = { ...r, bentuk: { ...r.bentuk, tanpaAyat: {} } };
  assert.match(periksaPelajaran(pelajaran['10.5.json'], tanpa).join('\n'), /cuma boleh di uraian/);
  assert.match(periksaMateri(tanpa).join('\n'), /istilah\.mafulmaah\S* bentuk contoh cuma boleh di uraian/);
  assert.match(periksaMateri({ ...r, bentuk: { ...r.bentuk, tanpaAyat: { 'وَالْجَيْشَ': '' } } }).join('\n'), /alasannya belum diisi/);
  assert.match(periksaMateri({ ...r, bentuk: { ...r.bentuk, tanpaAyat: { 'زَيْدَنِ': 'x' } } }).join('\n'), /belum ada di bentuk/);
});

test('pelengkap kalimat di Tahap 10 mengikuti label sumber, dan yang meragukan tidak dipakai', () => {
  const uji = (syarat, hasil, ...lokasi) => {
    for (const l of lokasi) assert.equal(penuhi(`isim=${syarat}`, r.kata.get(l), r), hasil, `${syarat} ${l} ${r.kata.get(l).teks}`);
  };
  uji('maful-muthlaq', true, '80:25:4', '89:19:3');
  uji('maful-muthlaq', false, '80:25:3', '110:1:3');
  uji('zharaf', true, '82:15:2', '78:12:2');
  uji('zharaf', false, '2:48:2', '1:4:2'); // akan hari itu, dan hari pembalasan yang jar
  uji('hal', true, '28:21:3', '110:2:7');
  uji('hal', false, '1:6:3');
  uji('tamyiz', true, '12:4:10', '19:4:9');
  uji('tamyiz', false, '28:21:3');
  uji('maful-liajlih', true, '2:19:15');
  uji('mustatsna', true, '73:2:4', '2:34:8');
  uji('mustatsna', false, '3:144:4'); // إِلَّا رَسُولٌ, khabar
  uji('isim-la', true, '2:2:4');
  uji('munada', true, '11:48:2', '12:29:1');
  uji('munada', false, '71:21:2');
  uji('badal', true, '7:142:15');
  // Kedua penguat di 15:30, walaupun sumber memberi label lain ke أَجْمَعُونَ. كُلّ tanpa dhamir bukan penguat.
  uji('taukid', true, '15:30:3', '15:30:4');
  uji('taukid', false, '97:4:8', '74:38:1');
  uji('adad', true, '69:7:3', '97:3:5', '74:30:2');
  uji('adad', null, '112:1:4'); // أَحَدٌ
  uji('adad', false, '69:7:4');
});

test('pilihan dua kata di Tahap 10 memenuhi syarat kalau salah satu katanya memenuhi', () => {
  const masalah = (ayat, a, b) => {
    const p = salin(pelajaran['10.3.json']);
    const teks = [a, b].map((n) => r.kata.get(`${ayat}:${n}`).teks).join(' ');
    p.cek.soal[0].pilihan[0] = { lokasi: `${ayat}:${a}-${b}`, teks, alasan: 'x' };
    return periksaPelajaran(p, r).join('\n');
  };
  assert.match(masalah('62:11', 8, 9), /juga memenuhi isim=hal/);
  assert.doesNotMatch(masalah('104:2', 2, 3), /juga memenuhi/);
});

test('wawu sumpah, lam penguat, dan fi\'il khusus dikenali dari sumbernya', () => {
  const cek = (syarat, lokasi) => penuhi(syarat, r.kata.get(lokasi), r);
  assert.equal(cek('isim=sumpah', '95:1:1'), true); // وَٱلتِّينِ
  assert.equal(cek('isim=sumpah', '95:1:2'), false); // وَٱلزَّيْتُونِ, wawunya menyambung
  assert.equal(cek('isim=penguat', '85:12:4'), true); // لَشَدِيدٌ
  assert.equal(cek('isim=penguat', '100:6:3'), false); // لِرَبِّهِۦ, lamnya huruf jar
  for (const [l, hampir, pujian] of [['2:20:1', true, false], ['17:8:1', true, false], ['38:30:4', false, true], ['67:6:6', false, true], ['96:2:1', false, false]]) {
    assert.deepEqual([cek('fiil=hampir', l), cek('fiil=pujian', l)], [hampir, pujian], l);
  }
});

test('mudhaf ilaih di Tahap 11 dikenali, dan yang meragukan ditolak', () => {
  const cek = (lokasi) => penuhi('isim=mudhaf-ilaih', r.kata.get(lokasi), r);
  assert.equal(cek('113:1:4'), true); // ٱلْفَلَقِ
  assert.equal(cek('1:4:2'), true); // يَوْمِ, sekaligus mudhaf
  assert.equal(cek('113:1:3'), false); // بِرَبِّ, majrur
  assert.equal(cek('113:3:4'), false); // إِذَا
  assert.equal(cek('113:3:5'), false); // وَقَبَ, fi'il
  assert.equal(cek('113:2:3'), null); // مَا, mabni
  assert.equal(cek('110:3:3'), null); // رَبِّكَ, kata gantinya juga mudhaf ilaih
  assert.equal(cek('94:5:3'), null); // ٱلْعُسْرِ sesudah مَعَ
});
