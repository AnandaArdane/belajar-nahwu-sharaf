// Membaca i'rab yang mungkin dari tulisan akhir mudhari', tanpa melihat label sumber.

const FATHAH = '\u064E';
const DHAMMAH = '\u064F';
const KASRAH = '\u0650';
const TASYDID = '\u0651';
const SUKUN = '\u0652';
const ALIF_KECIL = '\u0670';
const HARAKAT = [FATHAH, DHAMMAH, KASRAH];

// Huruf, termasuk tatweel serta wawu dan ya kecil yang dibaca panjang. Selain itu tanda.
const HURUF = /[\u0621-\u064A\u0671\u06E5\u06E6]/u;
const HAMZAH = new Set([...'ءأإؤئ']);
const ILLAT = new Set(['و', 'ي']);

const hasil = (tanda, ...irab) => ({ tanda, irab });
const GAGAL = { tanda: null, irab: [] };

/** Huruf terakhir, tandanya, dan harakat terakhir sebelumnya. */
function akhir(teks) {
  // Alif yang tidak dibaca di akhir, misalnya يَرْجُوا۟ dan يَعْبَؤُا۟.
  const t = teks.replace(/ا\u06DF$/u, '');
  let i = t.length - 1;
  while (i >= 0 && !HURUF.test(t[i])) i -= 1;
  const tanda = [...t.slice(i + 1)].filter((c) => c !== '\u0653').join('');
  const sebelum = [...t.slice(0, i)].filter((c) => HARAKAT.includes(c) || c === SUKUN).at(-1);
  return { huruf: t[i], tanda, sebelum };
}

/** Af'al khamsah: ada nun berarti rafa', tanpa nun berarti nashab atau jazm. */
function khamsah(teks, pelaku, objek) {
  if (/نَ$/u.test(pelaku) || /نِ$/u.test(pelaku)) return hasil('tsubut-nun', 'rafa');
  if (!pelaku && /[يى]\u0653?نَ$/u.test(teks)) return hasil('tsubut-nun', 'rafa');
  // تُحَـٰٓجُّوٓنِّى: nun rafa'-nya melebur ke nun berikutnya, jadi tidak bisa dibaca dari tulisan.
  if (/^ن\S*\u0651/u.test(objek)) return GAGAL;
  return hasil('hadzf-nun', 'nashab', 'jazm');
}

function naqish(teks, akar) {
  const { huruf, tanda, sebelum } = akhir(teks);
  if (tanda === ALIF_KECIL || huruf === 'ا' || (huruf === 'ى' && !tanda && sebelum === FATHAH)) {
    return hasil('taqdir', 'rafa', 'nashab');
  }
  const yaWawu =
    ('ىيۦ'.includes(huruf) && sebelum === KASRAH) || ('وۥ'.includes(huruf) && sebelum === DHAMMAH);
  if (yaWawu && !tanda) return hasil('taqdir', 'rafa');
  if (yaWawu && tanda === FATHAH) return hasil('fathah', 'nashab');
  // Huruf 'illat hilang: huruf terakhir yang tersisa adalah huruf akar kedua. Hamzah رَأَىٰ juga hilang.
  const kedua = akar.join('') === 'رءي' ? 'ر' : akar.at(-2);
  const sama = huruf === kedua || (kedua === 'ء' && HAMZAH.has(huruf));
  if (sama && HARAKAT.includes(tanda.replace(TASYDID, ''))) {
    return hasil('hadzf-illat', 'jazm');
  }
  return GAGAL;
}

function shahih(teks, akar, sebelumWashal) {
  const { huruf, tanda } = akhir(teks);
  const ketiga = akar.at(-1);
  // Huruf akar ketiga hilang, misalnya لَمْ يَكُ.
  if (ketiga === 'ء' ? !(HAMZAH.has(huruf) || tanda.includes('\u0654')) : huruf !== ketiga) return GAGAL;
  const t = tanda.replace('\u0654', '');
  if (t.includes(TASYDID)) {
    // Huruf bertasydid tidak bisa disukunkan, jadi jazmnya juga berharakat: لَا يَضُرُّكُمْ.
    const h = t.replace(TASYDID, '');
    if (h === FATHAH) return hasil('fathah', 'nashab', 'jazm');
    if (h === DHAMMAH) return hasil('dhammah', 'rafa', 'jazm');
    return GAGAL;
  }
  if (t === DHAMMAH) return hasil('dhammah', 'rafa');
  if (t === FATHAH) return hasil('fathah', 'nashab');
  if (t === SUKUN || t === '') return hasil('sukun', 'jazm');
  // Sukun yang dibaca kasrah karena bertemu hamzah washal: لَمْ يَكُنِ ٱللَّهُ.
  if (t === KASRAH && sebelumWashal) return hasil('sukun-kasrah', 'jazm');
  return GAGAL;
}

/**
 * @param {object} v teks fi'il, `akar` (larik huruf), `khamsah`, teks `pelaku` dan `objek` yang
 *   bersambung, dan `sebelumWashal`: langsung diikuti kata berhamzah washal.
 * @returns {{tanda: string|null, irab: string[]}} semua i'rab yang mungkin menurut tulisannya.
 */
export function bacaBentuk(v) {
  // Bacaan isymam di تَأْمَ۫نَّا: dhammahnya hanya diisyaratkan.
  if (v.teks.includes('\u06EB')) return GAGAL;
  if (v.khamsah) return khamsah(v.teks, v.pelaku, v.objek);
  if (ILLAT.has(v.akar.at(-1))) return naqish(v.teks, v.akar);
  return shahih(v.teks, v.akar, v.sebelumWashal);
}
