import assert from 'node:assert/strict';
import { test } from 'node:test';
import { bacaFolder, bacaRujukan } from '../pelajaran/rujukan.mjs';
import { bisaDicari, hitung, periksaBank } from './periksa.mjs';

const r = bacaRujukan();
const pelajaran = bacaFolder('data/pelajaran/');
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
  const masalah = periksaBank(b, pelajaran, r);
  assert.ok(masalah.some((m) => pesan.test(m)), `${pesan} tidak ada di:\n${masalah.join('\n') || '(lulus)'}`);
}

test('bank soal yang tersimpan lulus', () => {
  assert.deepEqual(periksaBank(bank, pelajaran, r), []);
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
  ditolak((b) => { b['1.3.json'].latihan[0].jenis = 'buru'; }, /buru belum boleh ada di bank/);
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

test('soal bisa dibalik hanya kalau katanya satu-satunya jawaban', () => {
  const cari = (nyala) => {
    const l = Object.values(bank).flatMap((b) => b.latihan).find((x) => x.soal.some((s) => s.nyala === nyala));
    return bisaDicari(l.soal.find((s) => s.nyala === nyala), l, r);
  };
  assert.equal(cari('112:1:3'), true);
  // Dua kata, dan kata berawalan.
  assert.equal(cari('96:2:1-2'), false);
  assert.equal(cari('91:6:1'), false);
  assert.equal(cari('114:5:5'), true);
});
