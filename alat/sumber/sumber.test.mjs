import assert from 'node:assert/strict';
import { test } from 'node:test';
import { periksa } from './periksa.mjs';

const repo = {
  wajib: ['data/sumber/quranenc', 'aset/font/A.ttf'],
  ada: (b) => b !== 'hilang',
  versiArti: '1.0.1',
};
const data = (ubah = {}) => ({
  format: 1,
  sumber: [
    { isi: 'Arti ayat', nama: 'QuranEnc', lisensi: 'versi 1.0.1', tautan: 'https://quranenc.com', berkas: ['data/sumber/quranenc'], ...ubah },
    { isi: 'Huruf', nama: 'A', lisensi: 'OFL 1.1', tautan: 'https://fonts.google.com', berkas: ['aset/font/A.ttf'] },
  ],
});

test('daftar yang lengkap diterima', () => {
  assert.deepEqual(periksa(data(), repo), []);
});

for (const [nama, ubah, pesan] of [
  ['data yang belum tercantum', { berkas: ['LICENSE'] }, /data\/sumber\/quranenc belum tercantum/],
  ['versi arti yang tertinggal', { lisensi: 'versi 1.0.0' }, /versinya harus 1\.0\.1/],
  ['tautan tanpa https', { tautan: 'http://quranenc.com' }, /https/],
  ['nama kosong', { nama: ' ' }, /nama belum diisi/],
  ['berkas yang tidak ada', { berkas: ['data/sumber/quranenc', 'hilang'] }, /hilang tidak ada/],
  ['bidang asing', { catatan: 'x' }, /catatan tidak dikenal/],
]) {
  test(`${nama} ditolak`, () => {
    assert.match(periksa(data(ubah), repo).join('\n'), pesan);
  });
}

test('format lain ditolak', () => {
  assert.match(periksa({ ...data(), format: 2 }, repo)[0], /format 2/);
});
