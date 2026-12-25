import assert from 'node:assert/strict';
import { test } from 'node:test';
import { bacaTabel, periksa } from './periksa.mjs';
import { bacaMorfologi, bacaTanzil, keArab } from './sumber.mjs';
import { KOLOM_KATA, bacaTsv, potong, susun } from './tabel.mjs';
import { jenis, uraikan } from './tag.mjs';

const tanzil = bacaTanzil();
const morfologi = bacaMorfologi();
const tabel = bacaTabel();
const kata = new Map(tabel.kata.map((k) => [k.lokasi, k]));
const potongan = (lokasi) => tabel.potongan.filter((p) => p.lokasi.startsWith(`${lokasi}:`));

test('tabel tersimpan lulus pemeriksaan', () => {
  assert.equal(tanzil.size, 6236);
  assert.deepEqual(periksa(tabel, tanzil, morfologi), []);
});

test('satu harakat, tanda, akar, atau bentuk yang berubah ketahuan', () => {
  const ubah = (lokasi, baru) => ({
    ...tabel,
    kata: tabel.kata.map((k) => (k.lokasi === lokasi ? { ...k, ...baru } : k)),
  });
  const gagal = (t, pola) => assert.match(periksa(t, tanzil, morfologi).join('\n'), pola);
  gagal(ubah('1:2:1', { teks: kata.get('1:2:1').teks.slice(0, -1) }), /1:2: teks berbeda/);
  gagal(ubah('2:2:4', { tanda: '-' }), /2:2: teks berbeda/);
  gagal(ubah('1:2:1', { akar: '-' }), /1:2:1: akar berbeda/);
  gagal(ubah('1:2:1', { bentuk: '-' }), /1:2:1: bentuk berbeda/);
  gagal({ ...tabel, kata: tabel.kata.slice(0, -1) }, /114:6: teks berbeda/);
});

test('empat ayat yang jumlah katanya berbeda', () => {
  for (const [lokasi, isi] of [['2:181:3', 'بَعْدَ'], ['8:6:4', 'بَعْدَ'], ['13:37:12', 'ٱلْعِلْمِ']]) {
    assert.equal(kata.get(lokasi).teks, isi);
  }
  assert.equal(kata.get('2:181:4').asal, '2:181:3');
  assert.equal(kata.get('2:181:5').asal, '2:181:4');
  assert.equal(kata.get('37:130:3').teks, 'إِلْ يَاسِينَ');
  assert.equal(kata.has('37:130:4'), false);
});

test('potongan mengikuti ejaan Tanzil', () => {
  // Hamzah di atas tatweel di Tanzil 1.1, hamzah biasa di data morfologi.
  const [al, sisa] = potong('\u0671\u0644\u0652\u0640\u0654\u064E\u0627', ['\u0671\u0644\u0652', '\u0621\u064E\u0627']);
  assert.equal(al, '\u0671\u0644\u0652');
  assert.equal(sisa, '\u0640\u0654\u064E\u0627');
  assert.throws(() => potong('كِتَابٌ', ['كِتَابً']), /tidak cocok/);
  assert.throws(() => potong('كِتَابٌ', ['كِتَاب']), /Sisa huruf/);
});

test('kata tanya dan syarat digolongkan menurut lemanya', () => {
  assert.equal(jenis('INTG', 'hal'), 'huruf');
  assert.equal(jenis('INTG', undefined), 'huruf');
  assert.equal(jenis('INTG', 'man'), 'isim');
  assert.equal(jenis('COND', '<in'), 'huruf');
  assert.throws(() => jenis('COND', 'baru'), /belum digolongkan/);
});

test('fitur yang tidak dikenal ditolak', () => {
  assert.equal(
    uraikan(['STEM', 'POS:V', 'IMPF', 'PASS', '(IV)', 'LEM:x', 'ROOT:ktb', '3MP', 'MOOD:JUS']).bentuk,
    'waktu=mudhari;bina=majhul;wazan=4;orang=3;jins=lk;jumlah=banyak;irab=jazm',
  );
  assert.throws(() => uraikan(['STEM', 'POS:N', 'BARU']), /tidak dikenal/);
  assert.throws(() => keArab('?'), /tidak dikenal/);
});

test('contoh kata: 1:5:2 dan 78:1:1', () => {
  assert.equal(kata.get('1:5:2').akar, 'ع ب د');
  assert.deepEqual(potongan('78:1:1').map((p) => [p.teks, p.jenis]), [['\u0639\u064E', 'huruf'], ['\u0645\u0651\u064E', 'isim']]);
});

test('format yang salah ditolak, dan penyusunan ulang tidak mengubah hasil', () => {
  assert.throws(() => bacaTsv('# format: 99\n', KOLOM_KATA), /Versi format/);
  assert.equal(susun(tanzil, morfologi).kata.length, tabel.kata.length);
});
