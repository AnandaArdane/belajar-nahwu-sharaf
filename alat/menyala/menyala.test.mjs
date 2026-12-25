import assert from 'node:assert/strict';
import { test } from 'node:test';
import { bacaTabel } from '../kata/periksa.mjs';
import { bacaRujukan } from '../pelajaran/rujukan.mjs';
import { bacaBerkas, susun, susunBerkas } from './susun.mjs';

const r = bacaRujukan();
const { potongan } = bacaTabel();
const [{ kata }] = susun(r, potongan).surah;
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
  assert.equal(pelajaran('1:4:1'), '4.11 pilah'); // مَـٰلِكِ
});

test('kosakata baru menyalakan katanya lebih awal', () => {
  const kosakata = new Map(r.kosakata).set('malik', { id: 'malik', ar: 'مَٰلِك', pelajaran: '2.1', arti: [] });
  const [baru] = susun({ ...r, kosakata }, potongan).surah;
  assert.equal(pelajaran('1:4:1', baru.kata), '2.1 arti');
});
