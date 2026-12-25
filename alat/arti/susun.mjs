// Menyusun data/arti/arti-ayat.json dari berkas XML QuranEnc di data/sumber/quranenc.
// Teks arti dan catatan kakinya disalin apa adanya, termasuk nomor catatan seperti [2].
import { readdirSync, writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { FORMAT, akar, baca } from './periksa.mjs';

const satu = (teks, pola, nama) => {
  const m = teks.match(pola);
  if (!m) throw new Error(`${nama} tidak ditemukan di XML`);
  return m[1];
};

function isi(ayat, tag, lokasi) {
  const m = ayat.match(new RegExp(`<${tag}>(?:<!\\[CDATA\\[([\\s\\S]*?)\\]\\]>)?</${tag}>`));
  if (!m) throw new Error(`<${tag}> di ${lokasi} tidak terbaca`);
  return m[1] ?? '';
}

export function susun(xml) {
  const ayat = {};
  for (const [, s, isiSurah] of xml.matchAll(/<sura number="(\d+)">([\s\S]*?)<\/sura>/g)) {
    for (const [, a, isiAyat] of isiSurah.matchAll(/<aya number="(\d+)">([\s\S]*?)<\/aya>/g)) {
      const lokasi = `${s}:${a}`;
      if (ayat[lokasi]) throw new Error(`${lokasi} muncul dua kali`);
      const catatan = isi(isiAyat, 'footnotes', lokasi);
      ayat[lokasi] = { arti: isi(isiAyat, 'translation', lokasi), ...(catatan && { catatan }) };
    }
  }
  return {
    format: FORMAT,
    sumber: {
      nama: 'Terjemahan Berbahasa Indonesia, Kompleks King Fahd, dari QuranEnc.com',
      kunci: satu(xml, /<id>(.*?)<\/id>/, 'id'),
      versi: satu(xml, /<updated_at>.*?\(v([\d.]+)-/, 'versi'),
      tautan: satu(xml, /<url>(.*?)<\/url>/, 'url'),
    },
    ayat,
  };
}

/** JSON dengan satu ayat per baris, supaya perubahan versi mudah dibaca di diff. */
export function tulis({ format, sumber, ayat }) {
  const baris = Object.entries(ayat).map(([k, v]) => `    ${JSON.stringify(k)}: ${JSON.stringify(v)}`);
  return `{\n  "format": ${format},\n  "sumber": ${JSON.stringify(sumber)},\n  "ayat": {\n${baris.join(',\n')}\n  }\n}\n`;
}

export function bacaSumber() {
  const berkas = readdirSync(new URL('data/sumber/quranenc/', akar)).filter((n) => n.endsWith('.xml'));
  if (berkas.length !== 1) throw new Error(`Harus ada satu XML di data/sumber/quranenc, ada ${berkas.length}`);
  return baca(`data/sumber/quranenc/${berkas[0]}`);
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  writeFileSync(new URL('data/arti/arti-ayat.json', akar), tulis(susun(bacaSumber())));
}
