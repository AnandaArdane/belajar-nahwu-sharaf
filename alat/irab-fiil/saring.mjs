// Menyaring i'rab mudhari'. Sebuah fi'il lolos hanya kalau tiga hal sepakat:
// label sumber, tulisan akhirnya, dan 'amil yang langsung mendahuluinya.
import { AMIL, cariAmil, menashabkan, pembuka } from './amil.mjs';
import { bacaBentuk } from './bentuk.mjs';

export const KOLOM_LOLOS = ['lokasi', 'irab', 'tanda', 'khamsah', 'amil', 'lokasi_amil'];
export const KOLOM_SISIH = ['lokasi', 'label', 'alasan'];

export const ALASAN = {
  mabni: "Bersambung nun para perempuan atau nun penguat, jadi bukan mu'rab atau perlu dibahas sendiri",
  'label-bentuk': 'Label tidak cocok dengan tulisan akhirnya',
  'label-amil': "Label tidak cocok dengan 'amil di depannya",
  'bentuk-ragu': 'Tulisan akhirnya tidak cukup untuk memastikan',
  'amil-ragu': "Lebih dari satu 'amil mungkin",
  syarat: 'Fi’il syarat, dikurasi di pelajaran 7.4',
  'tanpa-amil': "Nashab atau jazm yang 'amilnya tidak tepat di depannya, misalnya karena 'athaf atau jawab syarat",
  'mungkin-madhi': 'Tulisannya bisa juga dibaca sebagai madhi',
};

const kataDari = (lokasi) => lokasi.slice(0, lokasi.lastIndexOf(':'));
const ayatDari = (lokasi) => lokasi.split(':').slice(0, 2).join(':');
export const uraiBentuk = (bentuk) =>
  bentuk === '-' ? {} : Object.fromEntries(bentuk.split(';').map((b) => b.split('=')));

/** Label sumber. Mudhari' tanpa keterangan berarti rafa' (data/olahan/README.md). */
export const label = (b) => b.irab ?? 'rafa';

/** Lema ditulis dalam bentuk madhi. Awalan madhi أَفْعَلَ, تَفَعَّلَ, dan تَفَاعَلَ juga awalan mudhari'. */
const miripMadhi = (teks, lema, b) =>
  (lema.endsWith('ىٰ') && teks === lema) ||
  (b.wazan === '4' && teks.startsWith('أَ')) ||
  (['5', '6'].includes(b.wazan) && teks.startsWith('تَ') && !teks.startsWith('تَتَ'));

/** Huruf mudhari' harus sesuai pelakunya. نَهَىٰكُمْ berlabel mudhari' “dia”, padahal madhi. */
function awalanCocok(teks, b) {
  const awal = teks.replace(/^\u0640/u, '')[0];
  if (b.orang === '1') return b.jumlah === 'satu' ? 'أءـؤ'.includes(awal) || teks.startsWith('\u0640') : awal === 'ن';
  if (b.orang === '2') return awal === 'ت';
  return awal === 'ي' || awal === 'ت';
}

function nilai(ayat, i) {
  const f = ayat[i];
  const b = uraiBentuk(f.bentuk);
  const irab = label(b);
  const kata = kataDari(f.lokasi);
  const akhiran = [];
  for (let j = i + 1; j < ayat.length && kataDari(ayat[j].lokasi) === kata; j += 1) akhiran.push(ayat[j]);

  if (akhiran.some((a) => a.kelas === 'EMPH') || (b.jumlah === 'banyak' && b.jins === 'pr')) {
    return { alasan: 'mabni' };
  }

  const khamsah =
    b.jumlah === 'dua' || (b.jumlah === 'banyak' && b.orang !== '1') ||
    (b.orang === '2' && b.jins === 'pr' && b.jumlah === 'satu');
  const adaPelaku = khamsah && akhiran[0]?.kelas === 'PRON' && !(b.jumlah === 'satu');
  if (khamsah && b.jumlah !== 'satu' && !adaPelaku) return { alasan: 'bentuk-ragu' };
  const sesudah = ayat[i + 1 + akhiran.length];
  const bentuk = bacaBentuk({
    teks: f.teks,
    akar: f.akar.split(' '),
    khamsah,
    pelaku: adaPelaku ? akhiran[0].teks : '',
    objek: akhiran.slice(adaPelaku ? 1 : 0).map((a) => a.teks).join(''),
    sebelumWashal: !akhiran.length && Boolean(sesudah?.teks.startsWith('ٱ')),
  });
  if (!bentuk.irab.length) return { alasan: 'bentuk-ragu' };
  if (!bentuk.irab.includes(irab)) return { alasan: 'label-bentuk' };
  if (!awalanCocok(f.teks, b)) return { alasan: 'mungkin-madhi' };
  if (miripMadhi(f.teks, f.lema, b) && (bentuk.tanda === 'taqdir' || bentuk.irab.length > 1)) {
    return { alasan: 'mungkin-madhi' };
  }

  const sebelum = ayat.slice(0, i);
  const { amil, letak, denganLa, ragu, athaf } = cariAmil(sebelum, kata);
  if (ragu) return { alasan: ragu };
  // Ada fi'il atau huruf yang i'rabnya bisa menular ke fi'il ini.
  const bisaMenular =
    sebelum.some((p) => pembuka(p) && p !== letak) ||
    sebelum.some((p) => p.jenis === 'fiil' && (/waktu=amr/.test(p.bentuk) || /irab=/.test(p.bentuk)));

  if (!amil) {
    if (irab !== 'rafa') return { alasan: 'tanpa-amil' };
    // Tulisannya belum memastikan rafa', jadi semua sebab lain harus tidak ada.
    if (bentuk.irab.length > 1 && (bisaMenular || (athaf && sebelum.length === 1))) {
      return { alasan: 'bentuk-ragu' };
    }
    return { irab, tanda: bentuk.tanda, khamsah, amil: '-', lokasi_amil: '-' };
  }

  if (AMIL[amil] !== irab) return { alasan: 'label-amil' };
  if (amil === 'syarat') return { alasan: 'syarat' };
  const pasti = bentuk.irab.length === 1;
  // أَلَّا تَعْبُدُوا۟: لَا-nya bisa nafi (nashab) atau larangan (jazm).
  if (denganLa && !pasti) return { alasan: 'amil-ragu' };
  // Lam berkasrah tanpa nun bisa lam yang menashabkan atau lam perintah.
  if (['lam', 'lam-juhud', 'lam-amr'].includes(amil) && !pasti && !letak.teks.includes('\u0652')) {
    return { alasan: 'amil-ragu' };
  }
  // Fa' bisa juga sekadar 'athaf ke fi'il nashab sebelumnya.
  if (amil === 'fa-sababiyyah') {
    const nashabLain = sebelum.some((p) =>
      (menashabkan(p) && p !== letak) || (p.jenis === 'fiil' && /irab=nashab/.test(p.bentuk)));
    if (!pasti || nashabLain) return { alasan: 'amil-ragu' };
  }
  // لَا bisa nafi, dan fi'ilnya mengikuti nashab, syarat, atau jawab perintah sebelumnya.
  if (amil === 'la-nahiyah' && laRagu(sebelum, letak)) return { alasan: 'amil-ragu' };
  return { irab, tanda: bentuk.tanda, khamsah, amil, lokasi_amil: letak.lokasi };
}

function laRagu(sebelum, la) {
  const lain = sebelum.filter((p) => p !== la);
  return lain.some(pembuka) || lain.some((p, i) => {
    if (p.jenis !== 'fiil') return false;
    const b = uraiBentuk(p.bentuk);
    // Larangan sebelumnya tidak membuat ragu, karena larangan ini punya لَا sendiri.
    return b.irab === 'nashab' || (b.irab === 'jazm' && lain[i - 1]?.kelas !== 'PRO');
  });
}

/** Semua mudhari' terbagi habis: lolos atau disisihkan dengan satu alasan. */
export function saring(potongan) {
  const perAyat = new Map();
  for (const p of potongan) {
    const a = ayatDari(p.lokasi);
    if (!perAyat.has(a)) perAyat.set(a, []);
    perAyat.get(a).push(p);
  }
  const lolos = [];
  const sisih = [];
  for (const ayat of perAyat.values()) {
    ayat.forEach((p, i) => {
      if (p.jenis !== 'fiil') return;
      const b = uraiBentuk(p.bentuk);
      if (b.waktu !== 'mudhari') return;
      const { alasan, ...isi } = nilai(ayat, i);
      if (alasan) sisih.push({ lokasi: p.lokasi, label: label(b), alasan });
      else lolos.push({ lokasi: p.lokasi, ...isi, khamsah: isi.khamsah ? 'ya' : 'tidak' });
    });
  }
  return { lolos, sisih };
}
