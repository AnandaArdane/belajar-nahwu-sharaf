import assert from 'node:assert/strict';
import { test } from 'node:test';
import { mirip, tolakCari } from '../pelajaran/balik.mjs';
import { bacaFolder, bacaRujukan } from '../pelajaran/rujukan.mjs';
import { hitung, periksaBank } from './periksa.mjs';
import { susun } from './susun.mjs';

const r = bacaRujukan();
const pelajaran = bacaFolder('data/pelajaran/');
const penutup = bacaFolder('data/penutup/');
const bank = bacaFolder('data/bank/');

const latihanAyat = (b, id) => b[`${id}.json`].latihan.find((l) => l.jenis === 'arti-ayat');
const soal = (b, id) => {
  const s = latihanAyat(b, id).soal[0];
  return { s, kunci: s.pilihan[s.jawab], pengecoh: (s.jawab + 1) % 4 };
};

/** Mengubah satu hal di bank yang lulus, lalu memastikan masalah yang dimaksud ditemukan. */
function ditolak(ubah, pesan) {
  const b = structuredClone(bank);
  ubah(b);
  const masalah = periksaBank(b, pelajaran, penutup, r);
  assert.ok(masalah.some((m) => pesan.test(m)), `${pesan} tidak ada di:\n${masalah.join('\n') || '(lulus)'}`);
}

test('bank soal yang tersimpan lulus', () => {
  assert.deepEqual(periksaBank(bank, pelajaran, penutup, r), []);
});

test('setelah 1.5 tersedia sedikitnya 280 soal', () => {
  const sampai = hitung(bank, pelajaran, r).slice(0, 5);
  assert.equal(sampai.at(-1).id, '1.5');
  assert.ok(sampai.reduce((n, h) => n + h.pelajaran + h.bank, 0) >= 280);
});

test('nama berkas, format, dan jenis latihannya diperiksa', () => {
  ditolak((b) => { b['1.3.json'].format = 2; }, /format 2 tidak dikenal/);
  ditolak((b) => { b['1.3.json'].id = '1.4'; }, /nama berkas harus sama/);
  ditolak((b) => { b['1.3.json'].id = '9.9'; }, /pelajaran 9\.9 tidak ada/);
  ditolak((b) => { b['1.3.json'].latihan[0].jenis = 'tashrif'; }, /tashrif belum boleh ada di bank/);
  ditolak((b) => { delete latihanAyat(b, '1.3').ayat; }, /bentuknya salah|harus berupa daftar/);
});

test('id soal unik di seluruh bank dan pelajaran', () => {
  ditolak((b) => { soal(b, '1.4').s.id = soal(b, '1.3').s.id; }, /sudah dipakai di berkas lain/);
  ditolak((b) => { soal(b, '1.3').s.id = 'soal-1'; }, /harus diawali bank-/);
  ditolak((b) => { latihanAyat(b, '1.3').soal[1].id = soal(b, '1.3').s.id; }, /sudah dipakai/);
});

test('kata yang sudah ditanyakan tidak ditanyakan lagi', () => {
  const lama = pelajaran['1.5.json'].latihan.find((l) => l.jenis === 'arti-ayat').soal[0].nyala;
  ditolak((b) => { soal(b, '1.5').s.nyala = lama; }, new RegExp(`${lama} sudah ditanyakan di`));
});

test('ayatnya sama dengan data, dipakai, dan bisa ditampilkan', () => {
  const ayat = (b) => latihanAyat(b, '1.3').ayat;
  ditolak((b) => { ayat(b)[0].kata.pop(); }, /katanya tidak sama/);
  ditolak((b) => { ayat(b).push(structuredClone(ayat(b)[0])); }, /ada dua/);
  ditolak((b) => { ayat(b).push({ lokasi: '103:1', kata: [r.kata.get('103:1:1').teks] }); }, /ayat 103:1 tidak dipakai/);
  // Tanda waqaf harus ikut persis seperti di data.
  ditolak((b) => { ayat(b)[0].kata[0] += ' \u06DA'; }, /katanya tidak sama/);
  ditolak((b) => {
    const a = Object.values(b).flatMap((x) => x.latihan).flatMap((l) => l.ayat ?? []).find((x) => x.kata.some((k) => k.includes(' ')));
    a.kata = a.kata.map((k) => k.split(' ')[0]);
  }, /katanya tidak sama/);
  ditolak((b) => { ayat(b)[0].kata.push(...ayat(b)[1].kata, ...ayat(b)[2].kata, ...ayat(b)[3].kata); }, /batasnya 36/);
});

test('kuncinya dikutip dari terjemahan', () => {
  ditolak((b) => { const { s } = soal(b, '1.4'); s.pilihan[s.jawab] = 'rahman'; }, /harus ditulis dengan teks, dari, dan kutipan/);
  ditolak((b) => { soal(b, '1.4').kunci.kutipan = 'bukan terjemahan'; }, /tidak ada di arti/);
  ditolak((b) => { soal(b, '1.4').s.alasan = 'Tanpa kutipan.'; }, /alasan tidak memuat kutipan/);
  ditolak((b) => { soal(b, '1.4').kunci.teks = 'bumi'; }, /tidak ada di kunci “bumi”/);
});

test('pengecoh tidak boleh juga benar, termasuk lewat arti lain', () => {
  const qala = (b) => latihanAyat(b, '1.5').soal.find((s) => s.pilihan[s.jawab].dari?.join() === 'qala');
  ditolak((b) => { const s = qala(b); s.pilihan[(s.jawab + 1) % 4] = 'yaqulu'; }, /juga arti yang benar/);
  ditolak((b) => { const { s, kunci, pengecoh } = soal(b, '1.3'); s.pilihan[pengecoh] = { teks: kunci.teks, alasan: 'Salah.' }; }, /juga arti yang benar/);
});

test('soal hanya memakai kosakata yang sudah diajarkan', () => {
  ditolak((b) => { const { s, pengecoh } = soal(b, '1.2'); s.pilihan[pengecoh] = 'ard'; }, /baru diajarkan di 1\.4/);
});

const soalBank = (b, jenis) => Object.values(b).flatMap((x) => x.latihan).filter((l) => l.jenis === jenis).flatMap((l) => l.soal);
const pertama = (b, jenis) => soalBank(b, jenis)[0];

test('soal dari arti ke kata Arab sama dengan hasil penyusunnya', () => {
  for (const [nama, b] of Object.entries(bank)) {
    const tersimpan = b.latihan.filter((l) => ['pilih-arab', 'cari-arti'].includes(l.jenis));
    assert.deepEqual(tersimpan, susun(b, r), `${nama} berbeda, jalankan npm run susun`);
  }
});

test('memilih kata Arab: hanya satu jawabannya', () => {
  const ubah = (f) => (b) => f(pertama(b, 'pilih-arab'));
  ditolak(ubah((s) => { s.arti = 'bukan artinya'; }), /“bukan artinya” bukan arti/);
  ditolak(ubah((s) => { s.pilihan[(s.jawab + 1) % 4] = s.pilihan[s.jawab]; }), /ada dua/);
  ditolak(ubah((s) => { s.pilihan[(s.jawab + 1) % 4] = 'ard'; }), /baru diajarkan di 1\.4/);
  // لِـ dan إِلَىٰ bisa saling menggantikan.
  assert.ok(mirip(r.kosakata.get('li'), r.kosakata.get('ila')));
  assert.ok(!mirip(r.kosakata.get('ard'), r.kosakata.get('qalb')));
});

test('mencari kata di ayat: data yang diubah ditolak', () => {
  const ubah = (f) => (b) => f(pertama(b, 'cari-arti'), soalBank(b, 'cari-arti'));
  ditolak(ubah((s) => { s.terjemahan += ' tambahan'; }), /terjemahan .* tidak sama dengan data/);
  ditolak(ubah((s) => { s.ayat.kata.pop(); }), /katanya tidak sama/);
  ditolak(ubah((s) => { s.kenal = { [s.cari]: { dari: [s.kosakata], teks: s.arti } }; }), /kenal menurut data/);
  ditolak(ubah((s, semua) => { Object.assign(semua[1], structuredClone(s), { id: 'bank-cari-lagi' }); }), /sudah dicari di/);
});

test('kata dicari hanya kalau menjadi satu-satunya jawaban', () => {
  const tolak = (ayat, nomor, kosakata, arti) => tolakCari({ ayat, cari: `${ayat}:${nomor}`, kosakata, arti }, r);
  for (const s of soalBank(bank, 'cari-arti')) assert.equal(tolakCari({ ...s, ayat: s.ayat.lokasi }, r), null, s.id);
  assert.match(tolak('91:6', 1, 'ard', 'bumi'), /berdiri sendiri/);
  assert.match(tolak('20:4', 4, 'ard', 'tanah'), /bukan arti/);
  assert.match(tolak('2:255', 1, 'allah', 'Allah'), /batasnya 10/);
  // قَالَ dan أَقُولُ di ayat yang sama.
  assert.ok(tolak('38:84', 1, 'qala', 'berfirman'));
});

test("soal i'rab menyebut kitab dan ayat rujukannya", () => {
  for (const jenis of ['buru', 'kenapa', 'kembar']) {
    ditolak((b) => { delete pertama(b, jenis).rujukan; }, /rujukan harus berisi kitab/);
    ditolak((b) => { pertama(b, jenis).rujukan = "I'rabul Qur'an, ad-Da'as 1:1"; }, /rujukan harus berisi kitab/);
    ditolak((b) => { const s = pertama(b, jenis); s.rujukan = s.rujukan.replace(/^.*(?= \d)/, 'Kata orang'); }, /rujukan harus berisi kitab/);
  }
});

test("jawaban soal i'rab dicocokkan dengan data", () => {
  ditolak((b) => { pertama(b, 'buru').jawab = []; }, /jawabannya menurut data|daftar/);
  ditolak((b) => { const s = pertama(b, 'kenapa'); s.jawab = (s.jawab + 1) % 3; }, /menurut data/);
  ditolak((b) => { const s = pertama(b, 'kembar'); s.jawab = 1 - s.jawab; }, /menurut data/);
});

test("soal i'rab tidak mengulang soal pelajaran atau bank", () => {
  const ulang = (jenis) => (b) => {
    const l = Object.values(b).flatMap((x) => x.latihan).find((x) => x.jenis === jenis);
    l.soal.push({ ...structuredClone(l.soal[0]), id: 'bank-lagi' });
  };
  for (const jenis of ['buru', 'kenapa', 'kembar']) ditolak(ulang(jenis), /sudah ditanyakan di bank-/);
  const lama = Object.values(pelajaran).flatMap((p) => p.latihan).find((l) => l.jenis === 'kenapa').soal[0];
  ditolak((b) => { Object.assign(pertama(b, 'kenapa'), structuredClone(lama), { id: 'bank-lagi' }); }, new RegExp(`sudah ditanyakan di ${lama.id}`));
});
