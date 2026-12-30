// Memeriksa data/kosakata/*.json: setiap arti punya rujukan, katanya memang ada
// di ayat rujukan, dan artinya memang tertulis di terjemahan ayat itu.
import { readdirSync, readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

export const FORMAT = 1;
const akar = new URL('../../', import.meta.url);
export const baca = (jalur) => readFileSync(new URL(jalur, akar), 'utf8');

/** Kata per ayat dari XML Tanzil. Tanda waqaf dan sajdah yang berdiri sendiri bukan kata. */
export function bacaKata(xml) {
  const kata = {};
  let surah;
  for (const m of xml.matchAll(/<sura index="(\d+)"|<aya index="(\d+)" text="([^"]*)"/g)) {
    if (m[1]) surah = m[1];
    else kata[`${surah}:${m[2]}`] = m[3].split(' ').filter((k) => /\p{L}/u.test(k));
  }
  return kata;
}

// Tatweel dan madd hanya tanda baca, jadi tidak dibandingkan.
const rapikanArab = (s) => s.normalize('NFD').replace(/[\u0640\u0653]/g, '');

/**
 * Apakah kata `ar` ada di dalam `teks`? Harakat huruf terakhir diabaikan karena
 * berganti menurut tempatnya di kalimat, kecuali untuk kata satu huruf. Huruf
 * pertama boleh bertasydid karena melebur dengan bunyi sebelumnya, seperti ٱلنَّاس.
 */
export function memuatKata(teks, ar) {
  const huruf = rapikanArab(ar).match(/\P{M}\p{M}*/gu) ?? [];
  if (huruf.length > 1) huruf.push(huruf.pop().replace(/\p{M}/gu, ''));
  const [awal = '', ...sisa] = huruf;
  // Tasydid ditulis sebelum alif kecil, seperti di ٱلصَّٰلِحَٰت.
  const bertasydid = awal.replace(/\u0670?$/, (alif) => `\u0651?${alif}`);
  return new RegExp(`${bertasydid}${sisa.join('')}`, 'u').test(rapikanArab(teks));
}

// Menyamakan ejaan: "Tuhan-ku" dan "Tuhanku", "Firʻawn" dan "Fir’aun".
const rapikanArti = (s) => s.toLowerCase().replace(/['‘’ʻ-]/g, '').replaceAll('aw', 'au');

/** Artinya harus menjadi awal kata di kutipan. Yang boleh menyusul hanya akhiran. */
export function memuatArti(kutipan, arti) {
  const aman = rapikanArti(arti).replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
  return new RegExp(`(?<!\\p{L})${aman}(ku|mu|nya|kah|lah)?(?!\\p{L})`, 'u').test(rapikanArti(kutipan));
}

/** Mengembalikan daftar masalah. Kosong berarti lulus. */
export function periksa(berkas, { artiAyat, kataAyat, kurikulum }) {
  const masalah = [];
  const id = new Set();
  const tahapPelajaran = new Map(kurikulum.pelajaran.map((p) => [p.id, p.tahap]));
  for (const [nama, data] of Object.entries(berkas)) {
    if (data.format !== FORMAT) {
      masalah.push(`${nama}: format ${data.format} tidak dikenal, seharusnya ${FORMAT}`);
      continue;
    }
    for (const k of data.kata) {
      const catat = (pesan) => masalah.push(`${nama} ${k.id}: ${pesan}`);
      if (!/^[a-z0-9-]+$/.test(k.id ?? '')) catat('id kosong atau salah tulis');
      if (id.has(k.id)) catat('id sudah dipakai');
      id.add(k.id);
      if (tahapPelajaran.get(k.pelajaran) !== data.tahap) catat(`pelajaran ${k.pelajaran} bukan bagian Tahap ${data.tahap}`);
      if (!k.ar) catat('tulisan Arabnya kosong');
      if (!k.arti?.length) catat('belum punya arti');
      for (const { arti, lokasi, kutipan } of k.arti ?? []) {
        if (!arti || !lokasi || !kutipan) {
          catat('arti, lokasi, dan kutipan wajib diisi');
          continue;
        }
        const [, ayat, nomor] = lokasi.match(/^(\d+:\d+):(\d+)$/) ?? [];
        const teks = kataAyat[ayat]?.[nomor - 1];
        if (!teks) catat(`lokasi ${lokasi} tidak ada`);
        else if (k.ar && !memuatKata(teks, k.ar)) catat(`${k.ar} tidak ada di ${lokasi} (${teks})`);
        if (!artiAyat[ayat]?.arti.includes(kutipan)) catat(`kutipan "${kutipan}" tidak ada di arti ${ayat}`);
        if (!memuatArti(kutipan, arti)) catat(`arti "${arti}" tidak ada di kutipan "${kutipan}"`);
      }
    }
  }
  return masalah;
}

export const bacaBerkas = () =>
  Object.fromEntries(
    readdirSync(new URL('data/kosakata/', akar))
      .filter((n) => n.endsWith('.json'))
      .map((n) => [n, JSON.parse(baca(`data/kosakata/${n}`))]),
  );

export const bacaRujukan = () => ({
  artiAyat: JSON.parse(baca('data/arti/arti-ayat.json')).ayat,
  kataAyat: bacaKata(baca('data/sumber/tanzil/quran-uthmani.xml')),
  kurikulum: JSON.parse(baca('kurikulum/kurikulum.json')),
});

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  const berkas = bacaBerkas();
  const masalah = periksa(berkas, bacaRujukan());
  if (masalah.length) {
    console.error(masalah.join('\n'));
    process.exit(1);
  }
  for (const [nama, d] of Object.entries(berkas)) {
    console.log(`Lulus: ${nama}, ${d.kata.length} kata, ${d.kata.flatMap((k) => k.arti).length} arti berujukan.`);
  }
}
