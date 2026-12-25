// Gambar di uji/ adalah layar "Ketuk tandanya" yang benar-benar digambar Flutter,
// satu yang sesuai desain dan empat yang sengaja disalahkan.
import assert from 'node:assert/strict';
import { test } from 'node:test';
import { bacaPng, bandingkan, hanyaDerau } from './gambar.mjs';

const baca = (nama) => bacaPng(new URL(`uji/${nama}.png`, import.meta.url));
const acuan = baca('acuan');

test('layar yang sesuai desain lolos', () => {
  assert.deepEqual(bandingkan(acuan, baca('benar')), []);
});

for (const [nama, arti] of [
  ['teks2', 'teks bergeser 2 px'],
  ['titik', 'titik di akhir kalimat hilang'],
  ['harakat', 'satu harakat hilang'],
  ['warna', 'warna kartu berbeda satu angka'],
]) {
  test(`ketahuan: ${arti}`, () => {
    assert.notDeepEqual(bandingkan(acuan, baca(nama)), []);
  });
}

test('daerah yang dikecualikan tidak dihitung', () => {
  const [daerah] = bandingkan(acuan, baca('harakat'));
  const kotak = { x: daerah.x0, y: daerah.y0, lebar: daerah.x1 - daerah.x0 + 1, tinggi: daerah.y1 - daerah.y0 + 1 };
  assert.deepEqual(bandingkan(acuan, baca('harakat'), [kotak]), []);
});

test('ukuran yang berbeda ditolak', () => {
  assert.throws(() => bandingkan(acuan, { ...acuan, width: 780, height: 1688 }), /780 × 1688/);
});

test('acuan lama hanya dipertahankan kalau bedanya derau', () => {
  assert.equal(hanyaDerau(acuan, baca('acuan')), true);
  assert.equal(hanyaDerau(acuan, baca('warna')), false);
});
