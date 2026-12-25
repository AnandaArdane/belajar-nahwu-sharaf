import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import { bacaTabel } from '../kata/periksa.mjs';
import { AKAR_REPO } from '../kata/sumber.mjs';
import { bacaBentuk } from './bentuk.mjs';
import { tulis } from './berkas.mjs';
import { ALASAN, saring } from './saring.mjs';

const { potongan } = bacaTabel();
const hasil = saring(potongan);
const lolos = new Map(hasil.lolos.map((l) => [l.lokasi, l]));
const sisih = new Map(hasil.sisih.map((s) => [s.lokasi, s]));
const kata = (peta, lokasi) => [...peta.values()].find((x) => x.lokasi.startsWith(`${lokasi}:`));

// Label sumber yang terbukti keliru, dikelompokkan menurut buktinya.
const KELIRU = {
  // Berlabel jazm, padahal nunnya masih ada, alifnya masih ada, atau akhirnya dhammah.
  jazm: `2:87:22 2:272:28 2:279:17 2:281:15 3:25:15 3:161:21 4:49:13 4:77:47 4:124:15 5:70:14 5:106:45
    6:160:16 8:60:33 10:47:12 10:54:21 16:111:15 17:71:14 20:107:2 21:47:7 22:46:16 23:62:12 36:54:3
    39:69:15 40:28:7 45:22:13 46:19:9`,
  // Berlabel nashab, padahal didahului إِنْ syarat, لَمْ, atau لَمَّا yang menjazmkan.
  nashab: `5:41:39 8:73:7 9:8:3 9:74:26 9:74:31 9:96:6 11:38:13 14:8:4 14:34:7 16:18:2 17:25:7 18:20:3
    18:29:19 22:42:2 24:32:9 24:54:16 29:18:2 33:54:2 35:4:2 35:14:2 35:25:2 39:7:2 39:7:12 47:36:7
    47:38:22 48:16:15 48:16:21 49:14:16 52:44:2 54:2:2 62:3:4`,
  // Tanpa label (rafa'), padahal jazm atau nashab.
  rafa: '2:85:16 2:85:18 18:82:33 24:32:11 28:86:5 33:37:25 35:16:4 74:52:7',
  // Berlabel mudhari', padahal madhi.
  madhi: '4:105:10 7:190:2 9:74:20 9:75:6 59:7:29 79:32:2',
};

test('label yang terbukti keliru tidak lolos', () => {
  for (const [label, daftar] of Object.entries(KELIRU)) {
    for (const lokasi of daftar.trim().split(/\s+/)) {
      assert.equal(kata(lolos, lokasi), undefined, `${lokasi} lolos`);
      const s = kata(sisih, lokasi);
      assert.ok(s, `${lokasi} tidak ada di daftar yang disisihkan`);
      if (label !== 'madhi') assert.equal(s.label, label, lokasi);
    }
  }
});

test("mengganti label fi'il yang lolos selalu membuatnya tersisih", () => {
  const perAyat = new Map();
  for (const p of potongan) {
    const a = p.lokasi.split(':', 2).join(':');
    if (!perAyat.has(a)) perAyat.set(a, []);
    perAyat.get(a).push(p);
  }
  for (const l of hasil.lolos) {
    const ayat = perAyat.get(l.lokasi.split(':', 2).join(':'));
    for (const salah of ['rafa', 'nashab', 'jazm'].filter((x) => x !== l.irab)) {
      const diubah = ayat.map((p) => {
        if (p.lokasi !== l.lokasi) return p;
        const tanpa = p.bentuk.replace(/;irab=\w+/, '');
        return { ...p, bentuk: salah === 'rafa' ? tanpa : `${tanpa};irab=${salah}` };
      });
      const masih = saring(diubah).lolos.some((x) => x.lokasi === l.lokasi);
      assert.equal(masih, false, `${l.lokasi} tetap lolos dengan label ${salah}`);
    }
  }
});

test("setiap mudhari' lolos atau disisihkan dengan alasan yang dikenal", () => {
  const mudhari = potongan.filter((p) => p.bentuk.includes('waktu=mudhari')).map((p) => p.lokasi);
  assert.equal(mudhari.length, 8330);
  assert.equal(lolos.size + sisih.size, mudhari.length);
  for (const l of mudhari) assert.notEqual(lolos.has(l), sisih.has(l), l);
  for (const s of sisih.values()) assert.ok(s.alasan in ALASAN, s.alasan);
});

test('contoh di pelajaran 7.1–7.3 lolos dengan jawaban yang sama', () => {
  const contoh = [
    ['2:55:5', 'nashab', 'lan', 'fathah'],
    ['20:33:2', 'nashab', 'kay', 'fathah'],
    ['16:44:6', 'nashab', 'lam', 'fathah'],
    ['8:33:4', 'nashab', 'lam-juhud', 'fathah'],
    ['20:61:10', 'nashab', 'fa-sababiyyah', 'fathah'],
    ['109:2:4', 'rafa', '-', 'tsubut-nun'],
    ['2:24:3', 'jazm', 'lam-nafi', 'hadzf-nun'],
    ['2:24:5', 'nashab', 'lan', 'hadzf-nun'],
    ['112:3:2', 'jazm', 'lam-nafi', 'sukun'],
    ['93:9:4', 'jazm', 'la-nahiyah', 'sukun'],
    ['80:23:3', 'jazm', 'lamma', 'hadzf-illat'],
  ];
  for (const [lokasi, ...harap] of contoh) {
    const l = kata(lolos, lokasi);
    assert.ok(l, `${lokasi}: ${kata(sisih, lokasi)?.alasan}`);
    assert.deepEqual([l.irab, l.amil, l.tanda], harap, lokasi);
  }
});

test('yang bisa dibaca dua cara tidak lolos', () => {
  // أَلَّا + tanpa nun, fa' setelah larangan, isymam, nun penguat, يَكُ, dan ya' yang tidak ditulis.
  for (const l of ['11:2:2', '2:35:16', '12:11:6', '102:6:1', '16:127:10', '18:64:5', '89:4:3']) {
    assert.equal(kata(lolos, l), undefined, l);
    assert.ok(kata(sisih, l), l);
  }
});

test('membaca akhir kata', () => {
  const baca = (teks, akar, lain = {}) =>
    bacaBentuk({ teks, akar: [...akar], khamsah: false, pelaku: '', objek: '', sebelumWashal: false, ...lain }).irab;
  const pelaku = (p, objek = '') => ({ khamsah: true, pelaku: p, objek });
  assert.deepEqual(baca('يَكْتُبُ', 'كتب'), ['rafa']);
  assert.deepEqual(baca('يَكْتُبَ', 'كتب'), ['nashab']);
  assert.deepEqual(baca('يَكْتُبْ', 'كتب'), ['jazm']);
  assert.deepEqual(baca('يَكْتُبِ', 'كتب'), []);
  assert.deepEqual(baca('يَكْتُبِ', 'كتب', { sebelumWashal: true }), ['jazm']);
  assert.deepEqual(baca('يَرُدَّ', 'ردد'), ['nashab', 'jazm']);
  assert.deepEqual(baca('يَهْدِى', 'هدي'), ['rafa']);
  assert.deepEqual(baca('يَهْدِىَ', 'هدي'), ['nashab']);
  assert.deepEqual(baca('يَهْدِ', 'هدي'), ['jazm']);
  assert.deepEqual(baca('يَرَىٰ', 'رءي'), ['rafa', 'nashab']);
  assert.deepEqual(baca('يَرَ', 'رءي'), ['jazm']);
  assert.deepEqual(baca('يَكْتُبُ', 'كتب', pelaku('ونَ')), ['rafa']);
  assert.deepEqual(baca('يَكْتُبُ', 'كتب', pelaku('وا۟')), ['nashab', 'jazm']);
  assert.deepEqual(baca('تَأْمُرُ', 'ءمر', pelaku('وٓ', 'نِّىٓ')), []);
});

test('berkas tersimpan sama dengan hasil penyaringan ulang', () => {
  for (const [nama, isi] of Object.entries(tulis(hasil))) {
    assert.equal(readFileSync(`${AKAR_REPO}data/olahan/${nama}`, 'utf8') === isi, true, nama);
  }
});
