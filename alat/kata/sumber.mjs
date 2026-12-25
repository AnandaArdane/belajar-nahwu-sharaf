// Membaca berkas sumber asli apa adanya: teks Tanzil dan data morfologi Quranic Arabic Corpus.
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

export const AKAR_REPO = fileURLToPath(new URL('../../', import.meta.url));
export const TANZIL = `${AKAR_REPO}data/sumber/tanzil/quran-uthmani.xml`;
export const MORFOLOGI = `${AKAR_REPO}data/sumber/quranic-corpus/quranic-corpus-morphology-0.4.txt`;

/** Tanda waqaf dan sajdah yang di teks Tanzil berdiri sendiri, dipisah spasi dari katanya. */
export const adalahTanda = (s) => /^[\u06D6-\u06DB\u06DC\u06E9]+$/u.test(s);

// Buckwalter yang diperluas: https://corpus.quran.com/java/buckwalter.jsp
const BUCKWALTER = {
  "'": 'ء', '>': 'أ', '&': 'ؤ', '<': 'إ', '}': 'ئ', A: 'ا', b: 'ب', p: 'ة', t: 'ت', v: 'ث',
  j: 'ج', H: 'ح', x: 'خ', d: 'د', '*': 'ذ', r: 'ر', z: 'ز', s: 'س', $: 'ش', S: 'ص', D: 'ض',
  T: 'ط', Z: 'ظ', E: 'ع', g: 'غ', _: '\u0640', f: 'ف', q: 'ق', k: 'ك', l: 'ل', m: 'م', n: 'ن',
  h: 'ه', w: 'و', Y: 'ى', y: 'ي', F: '\u064B', N: '\u064C', K: '\u064D', a: '\u064E',
  u: '\u064F', i: '\u0650', '~': '\u0651', o: '\u0652', '^': '\u0653', '#': '\u0654',
  '`': '\u0670', '{': '\u0671', ':': '\u06DC', '@': '\u06DF', '"': '\u06E0', '[': '\u06E2',
  ';': '\u06E3', ',': '\u06E5', '.': '\u06E6', '!': '\u06E8', '-': '\u06EA', '+': '\u06EB',
  '%': '\u06EC', ']': '\u06ED', ' ': ' ',
};

export function keArab(teks) {
  let hasil = '';
  for (const huruf of teks) {
    if (!(huruf in BUCKWALTER)) throw new Error(`Huruf Buckwalter tidak dikenal: ${huruf} di ${teks}`);
    hasil += BUCKWALTER[huruf];
  }
  return hasil;
}

/** Map "surah:ayat" -> teks ayat, persis seperti di berkas Tanzil. */
export function bacaTanzil(isi = readFileSync(TANZIL, 'utf8')) {
  const ayat = new Map();
  let surah;
  for (const m of isi.matchAll(/<sura index="(\d+)"|<aya index="(\d+)" text="([^"]*)"/g)) {
    if (m[1]) surah = m[1];
    else ayat.set(`${surah}:${m[2]}`, m[3]);
  }
  return ayat;
}

/** Baris data morfologi: { ayat, kata, potongan, bentuk, tag, fitur }. */
export function bacaMorfologi(isi = readFileSync(MORFOLOGI, 'utf8')) {
  const baris = [];
  for (const b of isi.split(/\r?\n/)) {
    const m = /^\((\d+:\d+):(\d+):(\d+)\)\t([^\t]*)\t([^\t]*)\t(.*)$/.exec(b);
    if (!m) continue;
    baris.push({
      ayat: m[1], kata: Number(m[2]), potongan: Number(m[3]),
      bentuk: m[4], tag: m[5], fitur: m[6].split('|'),
    });
  }
  return baris;
}

/** Blok hak cipta kedua sumber. Syarat pakainya meminta blok ini ikut di setiap berkas turunan. */
export function hakCipta() {
  const tanzil = /<!--([\s\S]*?)-->/.exec(readFileSync(TANZIL, 'utf8'))[1];
  const korpus = readFileSync(MORFOLOGI, 'utf8').split('LOCATION\t')[0];
  return [tanzil, korpus].map((t) =>
    t.split(/\r?\n/).map((b) => b.trimEnd()).filter(Boolean));
}
