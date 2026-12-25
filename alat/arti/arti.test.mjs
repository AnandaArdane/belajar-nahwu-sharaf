import assert from 'node:assert/strict';
import { test } from 'node:test';
import { ayatContoh, baca, bacaJumlahAyat, periksa } from './periksa.mjs';
import { bacaSumber, susun, tulis } from './susun.mjs';

const jumlah = bacaJumlahAyat(baca('data/sumber/tanzil/quran-data.xml'));
const kurikulum = JSON.parse(baca('kurikulum/kurikulum.json'));
const teksData = baca('data/arti/arti-ayat.json');
const data = () => JSON.parse(teksData);

test('data yang tersimpan lulus pemeriksaan', () => {
  assert.equal(jumlah.length, 114);
  assert.deepEqual(periksa(data(), jumlah, kurikulum), []);
});

test('data yang tersimpan sama persis dengan hasil susun dari sumber', () => {
  assert.ok(tulis(susun(bacaSumber())) === teksData, 'jalankan npm run susun');
});

test('semua ayat contoh Tahap 1–4 dan al-Fatihah punya arti', () => {
  const contoh = ayatContoh(kurikulum, 4);
  assert.ok(contoh.length > 0);
  for (const a of [...contoh, '1:3', '1:7']) assert.ok(data().ayat[a].arti.trim(), a);
});

test('ayat yang hilang, kosong, atau berlebih ditolak', () => {
  const d = data();
  delete d.ayat['1:3'];
  d.ayat['1:7'].arti = ' ';
  d.ayat['1:8'] = { arti: 'x' };
  assert.deepEqual(periksa(d, jumlah, kurikulum).slice(0, 3), ['1:3 tidak ada', '1:7 artinya kosong', '1:8 bukan ayat']);
  assert.equal(periksa({ ...data(), format: 2 }, jumlah, kurikulum).length, 1);
});

test('catatan kaki dan kurung siku disalin utuh', () => {
  const xml = `<id>x</id><url>u</url><updated_at>2025 (v1.2.3-xml.1)</updated_at>
<sura number="1"><aya number="1"><translation><![CDATA[Arti[1].]]></translation>
<footnotes><![CDATA[[1]. Catatan]]></footnotes></aya>
<aya number="2"><translation><![CDATA[Dua]]></translation><footnotes></footnotes></aya></sura>`;
  const h = susun(xml);
  assert.equal(h.sumber.versi, '1.2.3');
  assert.deepEqual(h.ayat, { '1:1': { arti: 'Arti[1].', catatan: '[1]. Catatan' }, '1:2': { arti: 'Dua' } });
});

test('lokasi yang salah tulis ditolak', () => {
  assert.throws(() => ayatContoh({ pelajaran: [{ id: 'x', tahap: 1, contoh: [{ lokasi: '2-3' }] }] }));
});
