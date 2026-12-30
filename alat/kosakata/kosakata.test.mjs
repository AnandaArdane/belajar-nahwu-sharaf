import assert from 'node:assert/strict';
import { test } from 'node:test';
import { bacaBerkas, bacaRujukan, memuatArti, memuatKata, periksa } from './periksa.mjs';

const rujukan = bacaRujukan();
const kata = (ubah = {}) => ({
  id: 'qalb', ar: 'قَلْب', pelajaran: '1.1',
  arti: [{ arti: 'hati', lokasi: '50:37:8', kutipan: 'mempunyai hati' }],
  ...ubah,
});
const uji = (...daftar) => periksa({ 'x.json': { format: 1, tahap: 1, kata: daftar } }, rujukan);
const arti = (ubah) => kata({ arti: [{ ...kata().arti[0], ...ubah }] });

test('semua berkas kosakata lulus', () => {
  assert.deepEqual(periksa(bacaBerkas(), rujukan), []);
});

test('Tahap 1 berisi 40 kata', () => {
  assert.equal(bacaBerkas()['tahap-1.json'].kata.length, 40);
});

test('arti tanpa rujukan yang cocok ditolak', () => {
  assert.deepEqual(uji(kata()), []);
  assert.match(uji(arti({ arti: 'jantung' }))[0], /tidak ada di kutipan/);
  assert.match(uji(arti({ kutipan: 'punya hati' }))[0], /tidak ada di arti 50:37/);
  assert.match(uji(arti({ kutipan: '' }))[0], /wajib diisi/);
  assert.match(uji(kata({ arti: [] }))[0], /belum punya arti/);
});

test('lokasi yang salah ditolak', () => {
  assert.match(uji(arti({ lokasi: '50:37:7' }))[0], /tidak ada di 50:37:7/);
  assert.match(uji(arti({ lokasi: '50:37:99' }))[0], /lokasi 50:37:99 tidak ada/);
  assert.match(uji(arti({ lokasi: '50:37' }))[0], /lokasi 50:37 tidak ada/);
});

test('id ganda, pelajaran di luar tahap, dan format lain ditolak', () => {
  assert.match(uji(kata(), kata())[0], /sudah dipakai/);
  assert.match(uji(kata({ pelajaran: '2.1' }))[0], /bukan bagian Tahap 1/);
  assert.match(periksa({ 'x.json': { format: 2 } }, rujukan)[0], /format 2/);
});

test('arti dicocokkan sebagai kata, dengan akhiran dan ejaan berbeda', () => {
  assert.ok(memuatArti('hartamu', 'harta'));
  assert.ok(memuatArti('Tuhan-ku', 'Tuhanku'));
  assert.ok(memuatArti('kepada Firʻawn', 'Fir’aun'));
  assert.ok(!memuatArti('kepada kaumnya', 'ke'));
  assert.ok(!memuatArti('dikatakan', 'kata'));
});

test('kata dicocokkan dengan teks ayat tanpa mengabaikan harakat di tengahnya', () => {
  assert.ok(memuatKata('وَٱلنَّاسِ', 'نَاس'));
  assert.ok(memuatKata('ٱلْكِتَـٰبُ', 'كِتَٰب'));
  assert.ok(memuatKata('ٱلصَّـٰلِحَـٰتِ', 'صَٰلِحَٰت'));
  assert.ok(memuatKata('لَآ', 'لَا'));
  assert.ok(memuatKata('وَلِلَّهِ', 'لِـ'));
  assert.ok(!memuatKata('مَن', 'مِنْ'));
  assert.ok(!memuatKata('لَكُمُ', 'لِـ'));
});
