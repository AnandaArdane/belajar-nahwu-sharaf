import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import { bacaTabel } from '../kata/periksa.mjs';
import { AKAR_REPO } from '../kata/sumber.mjs';
import { tulis } from './berkas.mjs';
import {
  DITOLAK, FIIL_MERAGUKAN, harakatAkhir, KASRAH_ASLI, KEDUDUKAN, MABNI, MAFUL_MERAGUKAN, SAUDARA_LAIN, SEPULUH, saring, TANDA,
} from './saring.mjs';
import { bacaTreebank, uraiTreebank } from './treebank.mjs';

const { potongan } = bacaTabel();
const treebank = await bacaTreebank();
const hasil = saring(potongan, treebank);
const perLokasi = new Map(potongan.map((p) => [p.lokasi, p]));
// Urutan harakat di teks Tanzil berbeda dari hasil ketikan, jadi disamakan dulu.
const samaTeks = (lokasi, teks) => assert.equal(perLokasi.get(lokasi)?.teks.normalize('NFC'), teks.normalize('NFC'), lokasi);
const lolos = new Map(hasil.lolos.map((l) => [l.lokasi, l]));
const sisih = new Map(hasil.sisih.map((s) => [s.lokasi, s]));

test('contoh yang susunannya jelas lolos dengan kedudukan yang benar', () => {
  const contoh = {
    '1:2:2:2': ['لَّهِ', 'majrur', 'jar'],
    '1:4:2:1': ['يَوْمِ', 'mudhaf-ilaih', 'jar'],
    '110:1:3:1': ['نَصْرُ', 'fail', 'rafa'],
    '96:2:2:2': ['إِنسَـٰنَ', 'maful-bih', 'nashab'],
    '39:62:1:1': ['ٱللَّهُ', 'mubtada', 'rafa'],
    '39:62:2:1': ['خَـٰلِقُ', 'khabar', 'rafa'],
    '2:20:21:1': ['ٱللَّهَ', 'isim-inna', 'nashab'],
    '2:20:25:1': ['قَدِيرٌ', 'khabar-inna', 'rafa'],
    '4:96:7:1': ['غَفُورًا', 'khabar-kana', 'nashab'],
    '4:96:6:1': ['ٱللَّهُ', 'isim-kana', 'rafa'],
    '4:28:7:2': ['إِنسَـٰنُ', 'naibul-fail', 'rafa'],
  };
  for (const [lokasi, [teks, kedudukan, irab]] of Object.entries(contoh)) {
    samaTeks(lokasi, teks);
    assert.equal(lolos.get(lokasi)?.kedudukan, kedudukan, `${lokasi}: ${sisih.get(lokasi)?.alasan}`);
    assert.equal(lolos.get(lokasi).irab, irab, lokasi);
  }
});

test('kedudukan, label, dan harakat setiap kata yang lolos saling cocok', () => {
  for (const l of hasil.lolos) {
    const p = perLokasi.get(l.lokasi);
    assert.equal(p.jenis, 'isim', l.lokasi);
    assert.ok(p.bentuk.split(';').includes(`irab=${l.irab}`), l.lokasi);
    assert.equal(KEDUDUKAN[l.kedudukan], l.irab, l.lokasi);
    assert.equal(l.tanda, TANDA[l.irab], l.lokasi);
    assert.equal(harakatAkhir(p.teks)?.tanda, l.tanda, l.lokasi);
    if (l.pasangan === '-') assert.equal(l.kedudukan, 'mubtada', l.lokasi);
    else assert.equal(perLokasi.get(l.pasangan)?.lokasi.split(':', 2).join(), l.lokasi.split(':', 2).join(), l.lokasi);
  }
});

test('setiap isim berlabel lolos atau disisihkan dengan alasan', () => {
  const isim = potongan.filter((p) => p.jenis === 'isim' && p.peran === 'inti' && /irab=/.test(p.bentuk));
  assert.equal(lolos.size + sisih.size, isim.length);
  for (const p of isim) assert.notEqual(lolos.has(p.lokasi), sisih.has(p.lokasi), p.lokasi);
  for (const s of hasil.sisih) assert.ok(s.alasan, s.lokasi);
});

test('kata yang tandanya bukan harakat asli tidak lolos', () => {
  for (const [lokasi, teks] of Object.entries({
    '1:2:4:2': 'عَـٰلَمِينَ', // jamak mudzakkar salim
    '2:2:7:3': 'مُتَّقِينَ',
    '29:44:3:2': 'سَّمَـٰوَٰتِ', // jamak mu'annats salim, nashab berkasrah
    '2:2:6:1': 'هُدًى', // harakatnya diperkirakan
  })) {
    samaTeks(lokasi, teks);
    assert.ok(sisih.has(lokasi), lokasi);
  }
  assert.equal(harakatAkhir('هُدًى'), null);
  assert.equal(harakatAkhir('شَيْـًٔا').tanda, 'fathah');
});

test('kata yang ditinjau dan diragukan tidak lolos', () => {
  for (const [lokasi, [teks, alasan]] of DITOLAK) {
    samaTeks(lokasi, teks);
    assert.equal(sisih.get(lokasi)?.alasan, `ditinjau: ${alasan}`, lokasi);
  }
  // إِنِّىٓ أَنَا۠ رَبُّكَ
  assert.equal(sisih.get('20:12:3:1')?.alasan, 'bisa jadi setelah dhamir pemisah');
});

test('setiap lema di daftar pengecualian ada di tabel', () => {
  const lema = new Set(potongan.flatMap((p) => [p.lema, p.lema.replace(/\d+$/, '')]));
  for (const daftar of [KASRAH_ASLI, MABNI, SEPULUH, SAUDARA_LAIN, FIIL_MERAGUKAN, MAFUL_MERAGUKAN]) {
    for (const l of daftar) assert.ok(lema.has(l), l);
  }
});

test('data yang tidak cocok membuat katanya disisihkan', () => {
  // ٱلْإِنسَـٰنَ di 96:2, maf'ul bih
  const lokasi = '96:2:2:2';
  const coba = (ubahPotongan, ubahToken) => {
    const h = saring(
      potongan.map((p) => (p.lokasi === lokasi ? { ...p, ...ubahPotongan } : p)),
      treebank.map((t) => (t.asal === lokasi ? { ...t, ...ubahToken } : t)),
    );
    return h.sisih.find((s) => s.lokasi === lokasi)?.alasan;
  };
  assert.equal(coba({}, {}), undefined);
  assert.equal(coba({ teks: 'إِنسَـٰنُ' }, {}), 'harakat tidak sesuai label');
  assert.equal(coba({}, { kasus: 'NOM' }), 'label i’rab kedua sumber berbeda');
  assert.equal(coba({}, { label: 'Subj', labelArab: 'فاعل' }), 'kedudukan tidak sesuai label i’rab');
  assert.equal(coba({}, { labelArab: 'حال' }), 'label Inggris dan Arabnya berbeda');
});

test('treebank yang tidak lengkap membuat penyaringan gagal', () => {
  assert.throws(() => saring(potongan, treebank.slice(0, -1)));
  assert.throws(() => uraiTreebank('sentence_id\ttoken_id\n1\t1'), /Kolom treebank tidak ada/);
});

test('berkas yang tersimpan sama dengan hasil penyaringan ulang', () => {
  for (const [nama, isi] of Object.entries(tulis(hasil))) {
    assert.ok(readFileSync(`${AKAR_REPO}data/olahan/${nama}`, 'utf8') === isi, nama);
  }
});
