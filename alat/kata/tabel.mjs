// Menyusun tabel kata dan potongan dari kedua sumber.
import { adalahTanda, hakCipta, keArab } from './sumber.mjs';
import { jenis, PERAN, tanpaAkar, uraikan } from './tag.mjs';

export const VERSI_FORMAT = 1;
export const KOLOM_KATA = ['lokasi', 'teks', 'tanda', 'jenis', 'akar', 'bentuk', 'asal'];
export const KOLOM_POTONGAN = [
  'lokasi', 'teks', 'peran', 'jenis', 'kelas', 'akar', 'lema', 'bentuk', 'asal',
];

// Satu-satunya beda ejaan yang diizinkan antara data morfologi (Tanzil 1.0.2) dan Tanzil 1.1.
// Di luar daftar ini penyusunan gagal, jadi kata yang hurufnya berbeda tidak mungkin lolos.
const BEDA_EJAAN = [
  ['\u0649\u0670', '\u0640\u0670'], // alif maqshurah + alif kecil
  ['\u0670', '\u0640\u0670'], // alif kecil
  ['\u06E5', '\u0640\u06E5'], // wawu kecil
  ['\u06E8', '\u0640\u06E8'], // nun kecil
  ['\u0621', '\u0640\u0654'], // hamzah
  ['\u06E6', '\u0640\u06E7'], // ya kecil
];

/** Memotong teks Tanzil mengikuti potongan morfologi. Gabungan hasilnya selalu sama dengan teksnya. */
export function potong(teks, potongan) {
  const hasil = [];
  let t = 0;
  for (const p of potongan) {
    const awal = t;
    for (let i = 0; i < p.length;) {
      if (teks[t] === p[i]) {
        t += 1;
        i += 1;
        continue;
      }
      const beda = BEDA_EJAAN.find(([lama, baru]) => p.startsWith(lama, i) && teks.startsWith(baru, t));
      if (!beda) throw new Error(`Teks tidak cocok: ${teks} dengan ${potongan.join('+')}`);
      i += beda[0].length;
      t += beda[1].length;
    }
    hasil.push(teks.slice(awal, t));
  }
  if (t !== teks.length) throw new Error(`Sisa huruf: ${teks} dengan ${potongan.join('+')}`);
  return hasil;
}

/** Kata satu ayat di Tanzil, masing-masing dengan tanda waqaf atau sajdah yang mengikutinya. */
export function kataTanzil(teksAyat) {
  const kata = [];
  for (const s of teksAyat.split(' ')) {
    if (!adalahTanda(s)) kata.push({ teks: s, tanda: [] });
    else if (kata.length) kata.at(-1).tanda.push(s);
    else throw new Error(`Ayat diawali tanda: ${teksAyat}`);
  }
  return kata;
}

const hurufDasar = (s) => s.replace(/[^\u0621-\u063A\u0641-\u064A\u0671]/gu, '').length;

/**
 * Memasangkan kata Tanzil dengan kata morfologi dalam satu ayat.
 * Dua hal yang ditulis berbeda di Tanzil 1.1:
 * - بَعْدَ مَا: satu kata morfologi dengan dua inti menjadi dua kata.
 * - إِلْ يَاسِينَ: satu nama dalam satu potongan tetap menjadi satu kata yang memuat spasi.
 */
export function pasangkan(kata, morfologi) {
  const hasil = [];
  let k = 0;
  for (const baris of morfologi) {
    const arab = baris.map((b) => keArab(b.bentuk));
    const utuh = arab.join('');
    const spasi = utuh.split(' ').length - 1;
    if (spasi) {
      const bagian = kata.slice(k, k + spasi + 1);
      if (bagian.slice(0, -1).some((b) => b.tanda.length)) throw new Error('Tanda di tengah nama');
      hasil.push({ teks: bagian.map((b) => b.teks).join(' '), tanda: bagian.at(-1).tanda, baris, arab });
      k += spasi + 1;
      continue;
    }
    const inti = baris.flatMap((b, i) => (b.fitur[0] === 'STEM' ? [i] : []));
    const pendek = kata[k] && hurufDasar(kata[k].teks) < hurufDasar(utuh);
    if (pendek && inti.length === 2) {
      const batas = inti[1];
      hasil.push({ ...kata[k], baris: baris.slice(0, batas), arab: arab.slice(0, batas) });
      hasil.push({ ...kata[k + 1], baris: baris.slice(batas), arab: arab.slice(batas) });
      k += 2;
      continue;
    }
    hasil.push({ ...kata[k], baris, arab });
    k += 1;
  }
  if (k !== kata.length) throw new Error(`Jumlah kata tidak cocok: ${k} dan ${kata.length}`);
  return hasil;
}

/** Huruf akar dipisah spasi. Di data morfologi hamzah akar ditulis A. */
const tulisAkar = (akar) => [...akar].map((h) => (h === 'A' ? 'ء' : keArab(h))).join(' ');

/** Angka di akhir lema membedakan lema yang tulisannya sama. */
const tulisLema = (lema) => {
  const [, huruf, nomor] = /^(.*?)(\d*)$/.exec(lema);
  return keArab(huruf) + nomor;
};

function barisPotongan(b, teks, lokasi) {
  const { lema, akar, bentuk } = uraikan(b.fitur);
  return {
    lokasi,
    teks,
    peran: PERAN[b.fitur[0]],
    jenis: jenis(b.tag, lema),
    kelas: b.tag,
    akar: akar ? tulisAkar(akar) : tanpaAkar(b.tag) ? '-' : '?',
    lema: lema ? tulisLema(lema) : '-',
    bentuk: bentuk || '-',
    asal: `${b.ayat}:${b.kata}:${b.potongan}`,
  };
}

export function susun(tanzil, morfologi) {
  const perAyat = new Map();
  for (const b of morfologi) {
    if (!perAyat.has(b.ayat)) perAyat.set(b.ayat, []);
    const daftar = perAyat.get(b.ayat);
    (daftar[b.kata - 1] ??= []).push(b);
  }
  if (perAyat.size !== tanzil.size) throw new Error('Jumlah ayat kedua sumber berbeda');
  const kata = [];
  const potongan = [];
  for (const [ayat, teksAyat] of tanzil) {
    pasangkan(kataTanzil(teksAyat), perAyat.get(ayat)).forEach((p, i) => {
      const lokasi = `${ayat}:${i + 1}`;
      const teks = potong(p.teks, p.arab);
      const bagian = p.baris.map((b, j) => barisPotongan(b, teks[j], `${lokasi}:${j + 1}`));
      const inti = bagian.filter((b) => b.peran === 'inti');
      if (!inti.length) throw new Error(`Kata tanpa inti: ${lokasi}`);
      const gabung = (kolom) => inti.map((b) => b[kolom]).join('+');
      kata.push({
        lokasi,
        teks: p.teks,
        tanda: p.tanda.join(' ') || '-',
        jenis: gabung('jenis'),
        akar: gabung('akar'),
        bentuk: gabung('bentuk'),
        asal: `${ayat}:${p.baris[0].kata}`,
      });
      potongan.push(...bagian);
    });
  }
  return { kata, potongan };
}

export function tulisTsv(kolom, baris) {
  const kepala = [
    `# format: ${VERSI_FORMAT}`,
    '# Dibuat oleh alat/kata/susun.mjs dari data/sumber. Jangan diubah dengan tangan.',
    '# Penjelasan kolom: data/olahan/README.md',
    ...hakCipta().flat(),
  ].map((b) => (b.startsWith('#') ? b : `# ${b}`));
  const isi = baris.map((b) => kolom.map((k) => b[k]).join('\t'));
  return `${[...kepala, kolom.join('\t'), ...isi].join('\n')}\n`;
}

export function bacaTsv(isi, kolom) {
  const baris = isi.split('\n');
  if (baris.pop() !== '') throw new Error('Berkas terpotong');
  if (baris[0] !== `# format: ${VERSI_FORMAT}`) throw new Error('Versi format tidak dikenal');
  const mulai = baris.findIndex((b) => !b.startsWith('#'));
  if (baris[mulai] !== kolom.join('\t')) throw new Error('Kolom tidak sesuai');
  return baris.slice(mulai + 1).map((b) => {
    const nilai = b.split('\t');
    if (nilai.length !== kolom.length) throw new Error(`Jumlah kolom salah: ${b}`);
    return Object.fromEntries(kolom.map((k, i) => [k, nilai[i]]));
  });
}
