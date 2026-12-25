// Arti tag dan fitur data morfologi.
// Rujukan: https://corpus.quran.com/documentation/tagset.jsp
//          https://corpus.quran.com/documentation/morphologicalfeatures.jsp

const ISIM = ['N', 'PN', 'ADJ', 'IMPN', 'PRON', 'DEM', 'REL', 'T', 'LOC'];
const FIIL = ['V'];
const HURUF = [
  'P', 'EMPH', 'IMPV', 'PRP', 'CONJ', 'SUB', 'ACC', 'AMD', 'ANS', 'AVR', 'CAUS', 'CERT', 'CIRC',
  'COM', 'COND', 'EQ', 'EXH', 'EXL', 'EXP', 'FUT', 'INC', 'INT', 'INTG', 'NEG', 'PREV', 'PRO',
  'REM', 'RES', 'RET', 'RSLT', 'SUP', 'SUR', 'VOC', 'DET',
];

export const JENIS = Object.fromEntries([
  ...ISIM.map((t) => [t, 'isim']),
  ...FIIL.map((t) => [t, 'fiil']),
  ...HURUF.map((t) => [t, 'huruf']),
  ['INL', 'muqattaah'],
]);

// Korpus menaruh semua kata tanya (INTG) dan kata syarat (COND) di kelompok partikel, padahal
// di nahwu sebagian besarnya isim. Rujukannya ada di data/olahan/README.md.
// Lema yang tidak terdaftar di sini membuat penyusunan gagal, bukan ditebak.
const TANYA_SYARAT = {
  INTG: {
    huruf: ['hal'],
    isim: ['maA', 'man', 'maA*aA', 'kayof', '>aY~', '>an~aY`', 'kam', '>ayon', 'mataY`', '>ay~aAn'],
  },
  COND: {
    huruf: ['<in', '<iyn', '<im~aA', '<il~am', 'law', 'lawolaA^', '>am~aA'],
    isim: ['man', 'maA', 'mahomaA', '>aY~', '>ayon', 'Hayov2', '<i*aA', '{l~a*iY'],
  },
};

// Kelas yang memang tidak dicari akarnya (kurikulum 4.9): huruf, kata ganti, kata tunjuk, “yang”.
const TANPA_AKAR = new Set([...HURUF, 'PRON', 'DEM', 'REL', 'INL']);

export function jenis(tag, lema) {
  if (!(tag in JENIS)) throw new Error(`Tag tidak dikenal: ${tag}`);
  if (lema && tag in TANYA_SYARAT) {
    for (const [j, daftar] of Object.entries(TANYA_SYARAT[tag])) if (daftar.includes(lema)) return j;
    throw new Error(`Lema ${tag} belum digolongkan: ${lema}`);
  }
  return JENIS[tag];
}

export const tanpaAkar = (tag) => TANPA_AKAR.has(tag);

export const PERAN = { PREFIX: 'awalan', STEM: 'inti', SUFFIX: 'akhiran' };

const ROMAWI = ['I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII', 'IX', 'X', 'XI', 'XII'];
const SAUDARA = { '<in~': 'inna', kaAn: 'kana', kaAd: 'kada' };
const LANGSUNG = {
  PERF: ['waktu', 'madhi'], IMPF: ['waktu', 'mudhari'], IMPV: ['waktu', 'amr'],
  'MOOD:SUBJ': ['irab', 'nashab'], 'MOOD:JUS': ['irab', 'jazm'],
  NOM: ['irab', 'rafa'], ACC: ['irab', 'nashab'], GEN: ['irab', 'jar'],
  INDEF: ['tertentu', 'nakirah'], VN: ['turunan', 'mashdar'],
};
const URUTAN = [
  'waktu', 'bina', 'turunan', 'wazan', 'orang', 'jins', 'jumlah', 'tertentu', 'irab', 'saudara',
];

/** Fitur satu potongan -> { lema, akar, bentuk }. Fitur yang tidak dikenal membuat gagal. */
export function uraikan(fitur) {
  const [peran, ...sisa] = fitur;
  if (!(peran in PERAN)) throw new Error(`Peran tidak dikenal: ${peran}`);
  let lema;
  let akar;
  const b = {};
  const isi = (kunci, nilai) => {
    if (kunci in b) throw new Error(`Fitur ${kunci} ganda di ${fitur.join('|')}`);
    b[kunci] = nilai;
  };
  const partisip = sisa.includes('PCPL');
  for (const f of sisa) {
    let m;
    if (f.startsWith('LEM:')) lema = f.slice(4);
    else if (f.startsWith('ROOT:')) akar = f.slice(5);
    else if (f.startsWith('SP:')) {
      if (!(f.slice(3) in SAUDARA)) throw new Error(`Kelompok tidak dikenal: ${f}`);
      isi('saudara', SAUDARA[f.slice(3)]);
    } else if (f in LANGSUNG) isi(...LANGSUNG[f]);
    else if (f === 'PCPL') continue;
    else if (f === 'ACT' && partisip) isi('turunan', 'isim-fail');
    else if (f === 'PASS') isi(...(partisip ? ['turunan', 'isim-maful'] : ['bina', 'majhul']));
    else if ((m = /^\(([IVX]+)\)$/.exec(f)) && ROMAWI.includes(m[1])) isi('wazan', ROMAWI.indexOf(m[1]) + 1);
    else if ((m = /^(?:PRON:)?([123])?([MF])?([SDP])?$/.exec(f)) && (m[1] || m[2] || m[3])) {
      if (m[1]) isi('orang', m[1]);
      if (m[2]) isi('jins', { M: 'lk', F: 'pr' }[m[2]]);
      if (m[3]) isi('jumlah', { S: 'satu', D: 'dua', P: 'banyak' }[m[3]]);
    } else if (peran === 'STEM' ? !f.startsWith('POS:') : !/^(.+\+|\+.+)$/.test(f)) {
      throw new Error(`Fitur tidak dikenal: ${f}`);
    }
  }
  const bentuk = URUTAN.filter((k) => k in b).map((k) => `${k}=${b[k]}`).join(';');
  return { lema, akar, bentuk };
}
