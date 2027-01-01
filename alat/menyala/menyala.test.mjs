import assert from 'node:assert/strict';
import { test } from 'node:test';
import { bacaTabel } from '../kata/periksa.mjs';
import { bacaRujukan } from '../pelajaran/rujukan.mjs';
import { bacaBerkas, susun, susunBerkas } from './susun.mjs';

const r = bacaRujukan();
const { potongan } = bacaTabel();
const [{ kata, arti }] = susun(r, potongan).surah;
const pelajaran = (lokasi, daftar = kata) => {
  const k = daftar.find((x) => x.lokasi === lokasi);
  return `${k.pelajaran} ${k.dasar}`;
};

test('berkasnya sesuai dengan data yang sekarang', () => {
  assert.equal(bacaBerkas(), susunBerkas());
});

test('semua kata al-Fatihah ada, dengan pelajaran yang ada di kurikulum', () => {
  assert.equal(kata.length, 29);
  assert.ok(kata.every((k) => r.urutan.has(k.pelajaran)));
});

test('menyala setelah arti semua bagiannya diajarkan', () => {
  assert.equal(pelajaran('1:1:1'), '1.3 arti'); // بِسْمِ
  assert.equal(pelajaran('1:2:4'), '1.8 arti'); // ٱلْعَـٰلَمِينَ
  assert.equal(pelajaran('1:7:8'), '1.6 arti'); // وَلَا menunggu لَا, bukan hanya وَ
});

test('atau setelah tandanya diajarkan', () => {
  assert.equal(pelajaran('1:6:2'), '2.2 tanda'); // ٱلصِّرَٰطَ
  assert.equal(pelajaran('1:6:1'), '3.1 tanda'); // ٱهْدِنَا
});

test('tanpa arti dan tanda, kata menyala di pelajaran memilah', () => {
  assert.equal(pelajaran('1:4:1'), '4.11 arti'); // مَـٰلِكِ
  const kosakata = new Map(r.kosakata);
  kosakata.delete('malik');
  const [lama] = susun({ ...r, kosakata }, potongan).surah;
  assert.equal(pelajaran('1:4:1', lama.kata), '4.11 pilah');
  assert.equal(lama.kata.find((k) => k.lokasi === '1:4:1').isi, 'Isim.');
});

test('kosakata baru menyalakan katanya lebih awal', () => {
  const kosakata = new Map(r.kosakata).set('malik', { id: 'malik', ar: 'مَٰلِك', pelajaran: '2.1', arti: [{ arti: 'yang menguasai', lokasi: '1:4:1' }] });
  const [baru] = susun({ ...r, kosakata }, potongan).surah;
  assert.equal(pelajaran('1:4:1', baru.kata), '2.1 arti');
});

test('keterangan kata menyebut arti atau jenisnya', () => {
  const isi = (lokasi) => kata.find((k) => k.lokasi === lokasi).isi;
  assert.equal(isi('1:7:8'), 'Artinya “dan tidak”.');
  assert.equal(isi('1:2:2'), 'Artinya “bagi Allah”.');
  assert.equal(isi('1:7:6'), 'Isim, karena diawali ال.');
  assert.equal(isi('1:6:1'), "Fi'il, atau kata kerja.");
  assert.equal(isi('1:4:1'), 'Artinya “yang menguasai”.');
  assert.equal(isi('1:7:5'), 'Artinya “bukan”.'); // غَيْرِ, akarnya juga memuat ya' tetapi itu bukan tanda
  // Fi'il baru diajarkan di 3.1, jadi belum disebut di 2.9.
  assert.equal(isi('1:5:2'), 'Ada di contoh pelajaran ini.');
});

test('arti setiap ayat ikut tanpa nomor catatan kaki', () => {
  assert.deepEqual(Object.keys(arti), ['1', '2', '3', '4', '5', '6', '7']);
  assert.equal(arti[2], 'Segala puji bagi Allah, Tuhan semesta alam.');
  assert.ok(Object.values(arti).every((a) => !a.includes('[')));
});
