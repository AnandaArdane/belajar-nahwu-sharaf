// Mencari 'amil yang langsung mendahului mudhari'. Label i'rab fi'ilnya sendiri tidak dilihat.

/** I'rab yang diminta setiap 'amil. Rujukan: pelajaran 7.1 dan 7.3 di kurikulum. */
export const AMIL = {
  an: 'nashab',
  lan: 'nashab',
  kay: 'nashab',
  hatta: 'nashab',
  lam: 'nashab',
  'lam-juhud': 'nashab',
  'fa-sababiyyah': 'nashab',
  'lam-nafi': 'jazm',
  lamma: 'jazm',
  'lam-amr': 'jazm',
  'la-nahiyah': 'jazm',
  syarat: 'jazm',
};

const kerangka = (teks) => teks.replace(/[^\u0621-\u063A\u0641-\u064A]/gu, '');
const punyaKasrah = (teks) => teks.includes('\u0650');

const adalahAn = (p) => p?.kelas === 'SUB' && p.lema === 'أَن';
const adalahKay = (p) => p?.lema === 'كَى';
const adalahLan = (p) => p?.lema === 'لَن';
const adalahLamNafi = (p) => p?.lema === 'لَم';
const adalahHatta = (p) => p?.kelas !== undefined && kerangka(p.teks) === 'حتى';
const adalahSyarat = (p) => p?.kelas === 'COND';
const SYARAT_JAZM = ['إِن', 'مَن', 'مَا', 'مَهْمَا', 'أَيْن', 'أَىّ'];
const adalahSyaratJazm = (p) => adalahSyarat(p) && SYARAT_JAZM.includes(p.lema);

/** Potongan yang bisa menashabkan mudhari'. */
export const menashabkan = (p) =>
  adalahAn(p) || adalahKay(p) || adalahLan(p) || adalahHatta(p) || ['PRP', 'CAUS'].includes(p.kelas);

/** Potongan yang bisa menashabkan atau menjazmkan fi'il lain di belakangnya lewat 'athaf atau syarat. */
export const pembuka = (p) =>
  menashabkan(p) || adalahLamNafi(p) || adalahSyarat(p) || p.kelas === 'IMPV' ||
  (p.kelas === 'REL' && ['مَن', 'مَا'].includes(p.lema)) || kerangka(p.teks) === 'لما';

/** Lam juhud: لَمْ atau مَا, lalu kana, lalu paling banyak satu isim, lalu lam. */
function jenisLam(sebelum) {
  let kana = -1;
  sebelum.forEach((p, i) => { if (p.jenis === 'fiil' && p.lema === 'كَانَ') kana = i; });
  const nafi = (p) => p && p.kelas === 'NEG' && ['مَا', 'لَم'].includes(p.lema);
  if (kana > 0 && nafi(sebelum[kana - 1])) {
    const antara = sebelum.slice(kana + 1).filter((p) => p.kelas !== 'DET');
    if (antara.every((p) => p.jenis === 'isim') && antara.length <= 1) return 'lam-juhud';
  }
  const adaNafi = sebelum.some((p, i) => p.jenis === 'fiil' && p.lema === 'كَانَ' && nafi(sebelum[i - 1]));
  return adaNafi ? null : 'lam';
}

/**
 * @param {object[]} sebelum potongan seayat sebelum fi'il itu, berurutan
 * @returns {{amil: string|null, letak?: object, denganLa?: boolean, ragu?: string}}
 */
export function cariAmil(sebelum, lokasiKata) {
  const p = sebelum.at(-1);
  if (!p) return { amil: null };
  const sekata = p.lokasi.startsWith(`${lokasiKata}:`);
  if (sekata) {
    if (p.kelas === 'PRP') {
      if (!punyaKasrah(p.teks)) return { amil: null, ragu: 'amil-ragu' };
      const amil = jenisLam(sebelum.slice(0, -1));
      return amil ? { amil, letak: p } : { amil: null, ragu: 'amil-ragu' };
    }
    if (p.kelas === 'IMPV') return { amil: 'lam-amr', letak: p };
    if (p.kelas === 'CAUS') return { amil: 'fa-sababiyyah', letak: p };
    return { amil: null, athaf: p.kelas === 'CONJ' };
  }
  if (adalahAn(p)) return { amil: 'an', letak: p };
  if (adalahLan(p)) return { amil: 'lan', letak: p };
  if (adalahKay(p)) return { amil: 'kay', letak: p };
  if (adalahHatta(p)) return { amil: 'hatta', letak: p };
  // Sebagian لَمَّا berlema لَم di sumber, jadi tulisannya diperiksa lebih dulu.
  if (kerangka(p.teks) === 'لما') return { amil: 'lamma', letak: p };
  if (adalahLamNafi(p)) return { amil: 'lam-nafi', letak: p };
  if (adalahSyaratJazm(p)) return { amil: 'syarat', letak: p };
  if (p.lema === 'لَا') {
    const q = sebelum.at(-2);
    if (adalahAn(q)) return { amil: 'an', letak: q, denganLa: true };
    if (adalahKay(q)) return { amil: 'kay', letak: q };
    if (adalahSyaratJazm(q)) return { amil: 'syarat', letak: q };
    if (p.kelas === 'PRO') return { amil: 'la-nahiyah', letak: p };
  }
  return { amil: null, athaf: p.kelas === 'CONJ' };
}
