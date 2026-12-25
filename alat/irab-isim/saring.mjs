// Menyaring i'rab isim: hanya kata yang kedudukan, label i'rab, dan harakat akhirnya saling cocok.
// Kata yang meragukan ditolak, bukan diperbaiki. Penjelasannya di README.md.

const IRAB = { NOM: 'rafa', ACC: 'nashab', GEN: 'jar' };
export const TANDA = { rafa: 'dhammah', nashab: 'fathah', jar: 'kasrah' };

const HARAKAT = {
  '\u064C': 'dhammah', '\u064F': 'dhammah', '\u064B': 'fathah', '\u064E': 'fathah',
  '\u064D': 'kasrah', '\u0650': 'kasrah',
};
const TANWIN = /[\u064B-\u064D]/u;
// Yang boleh berada di antara huruf terakhir dan harakatnya, atau setelah harakatnya:
// tatweel, syaddah, maddah, hamzah atas, tanda baca kecil (iqlab, alif yang tidak dibaca).
const HIASAN = /[\u0640\u0651\u0653-\u0655\u06D6-\u06DC\u06DF\u06E1-\u06E3\u06E8\u06EA-\u06ED]/gu;
const HURUF = /[\u0621-\u063A\u0641-\u064A\u0671]/u;

/** Harakat akhir yang tampak: { tanda, tanwin, huruf }, atau null kalau hurufnya tidak berharakat. */
export function harakatAkhir(teks) {
  const t = teks
    .replace(/\u0640([\u064B-\u0652\u0670]*)\u0654/gu, 'ء$1') // hamzah di atas garis sambung
    .replace(/(?<=[\u064B-\u0650][^\u0621-\u063A\u0641-\u064A]*)\u0627\u06DF$/u, '') // ٱلْمَلَؤُا۟
    .replace(HIASAN, '')
    .replace(/\u064B\u0627$/u, '\u064B'); // نَارًا
  const tanda = HARAKAT[t.at(-1)];
  const huruf = t.at(-2);
  if (!tanda || !HURUF.test(huruf ?? '')) return null;
  return { tanda, tanwin: TANWIN.test(t.at(-1)), huruf };
}

const hurufSaja = (s) => [...s].filter((h) => HURUF.test(h)).join('');

// Akarnya berakhir wawu atau ya dan huruf itu tidak tampak, tetapi kasrahnya memang tanda jar.
export const KASRAH_ASLI = new Set([
  'ٱسْم', 'ٱبْن', 'أَبٌ', 'أَخ', 'غَد', 'يَد', 'دَم', 'رِضْوَٰن', 'طُغْيَٰن', 'بُنْيَٰن', 'عُدْوَٰن', 'صَفْوَان',
]);

/** Alasan tanda i'rabnya bukan harakat asli yang tampak, atau null kalau aman. */
export function periksaTanda(kata, i) {
  const p = kata[i];
  const { irab, jumlah, jins } = p.bentuk;
  const akhir = harakatAkhir(p.teks);
  const yaMutakallim = (s) => s.kelas === 'PRON' && s.bentuk.orang === '1' && s.bentuk.jumlah === 'satu';
  if (kata.slice(i + 1).some(yaMutakallim)) return 'bersambung ya mutakallim';
  if (jumlah === 'dua') return 'mutsanna';
  if (!akhir) return 'harakat akhir tidak tampak';
  if (akhir.tanda !== TANDA[irab]) return 'harakat tidak sesuai label';
  const akar = p.akar.split(' ').at(-1);
  // ٱلْمُؤْمِنِينَ yang nashab juga berakhir fathah, padahal tandanya ya.
  if (irab !== 'rafa' && !akhir.tanwin && hurufSaja(p.teks).endsWith('ين')
      && (akar !== 'ن' || (irab === 'nashab' && jumlah === 'banyak' && jins === 'lk'))) {
    return 'jamak mudzakkar salim';
  }
  // هَادٍ yang jar juga berakhir kasrah, padahal tandanya diperkirakan pada ya yang dibuang.
  if (irab === 'jar' && /[وي]/u.test(akar) && !/[ويىءأؤئةتا]/u.test(akhir.huruf)
      && !KASRAH_ASLI.has(p.lema.replace(/\d+$/, ''))) return 'huruf terakhir akarnya dibuang';
  return null;
}

const LABEL = {
  gen: ['majrur', 'jar', 'مجرور'],
  Poss: ['mudhaf-ilaih', 'jar', 'مضاف إليه'],
  Subj: ['fail', 'rafa', 'فاعل'],
  Pass: ['naibul-fail', 'rafa', 'نائب فاعل'],
  Obj: ['maful-bih', 'nashab', 'مفعول به'],
  Pred: ['khabar', 'rafa', 'خبر'],
};
export const KEDUDUKAN = {
  ...Object.fromEntries(Object.values(LABEL).map(([k, irab]) => [k, irab])),
  mubtada: 'rafa',
  'isim-kana': 'rafa', 'khabar-kana': 'nashab', 'isim-inna': 'nashab', 'khabar-inna': 'rafa',
};

/** Kedudukan menurut label treebank saja: { kedudukan } atau { alasan }. */
export function bacaLabel(t, induk, anak) {
  const isim = /^subj ?<</.test(t.label);
  if (isim || /^pred ?<</.test(t.label)) {
    if (!t.labelArab.startsWith(isim ? 'اسم' : 'خبر')) return { alasan: 'label Inggris dan Arabnya berbeda' };
    // Kelompoknya dibaca dari data morfologi, karena nama di label treebank tidak seragam.
    const kelompok = induk?.kata?.bentuk.saudara;
    if (kelompok === 'kana' && induk.kata.jenis === 'fiil') return { kedudukan: isim ? 'isim-kana' : 'khabar-kana' };
    if (kelompok === 'inna' && induk.kata.kelas === 'ACC') return { kedudukan: isim ? 'isim-inna' : 'khabar-inna' };
    return { alasan: 'kedudukan di luar daftar' };
  }
  const khabar = anak.filter((a) => a.label === 'Pred');
  if (LABEL[t.label]) {
    const [kedudukan, , arab] = LABEL[t.label];
    if (t.labelArab !== arab) return { alasan: 'label Inggris dan Arabnya berbeda' };
    if (khabar.length) return { alasan: 'punya dua kedudukan' };
    return { kedudukan };
  }
  if (t.label === 'root' && khabar.length) return { kedudukan: 'mubtada' };
  return { alasan: 'kedudukan di luar daftar' };
}

// Isim yang akhirnya tetap, tetapi diberi label i'rab oleh sumber.
export const MABNI = new Set(['ـَٰٔن', 'يَوْمَئِذ', 'حَيْث']);
export const SEPULUH = new Set(['عَشَر', 'عَشْر', 'عَشْرَة', 'عَشَرَة']);
const KALIMAT = new Set(['NS', 'VS', 'SC', 'S', 'CS']);
const ISIM = new Set(['N', 'PN', 'ADJ']);
const KETERANGAN = new Set(['T', 'LOC']);
// Beramal seperti kana atau kada, tetapi tidak ditandai di data morfologi.
export const SAUDARA_LAIN = new Set([
  'ظَلَّ', 'زَالَ', 'زَالَت', 'أَبْرَحَ', 'تَفْتَؤُا۟', 'يَبِيتُ', 'تُمْسُ', 'تَصِيرُ', 'عَسَى', 'دَامُ', 'طَفِقَ', 'كَانَ',
]);

// Hasil meninjau semua pasangan fi'il dan maf'ul bih yang lolos aturan lain. Kelompok ini sering
// berupa keterangan waktu, tamyiz, hal, atau maf'ul muthlaq, atau diperselisihkan, jadi dilewati.
export const FIIL_MERAGUKAN = new Set([
  'قَالَ', 'شَآءَ', 'لَبِثَ', 'كَفَرَ', 'ءَامَنَ', 'كَثُرَ', 'كَفَىٰ', 'سَعَىٰ', 'تَطَوَّعَ', 'ٱزْدَادُ', 'قَعَدَ', 'زَعَمَ',
  'هَوَىٰ', 'غَنِمْ', 'ذَهَبَ', 'مَّشَ', 'أَحَاطَ', 'دَخَلَ', 'يَهْبِطُ', 'سَكَنَ', 'ظَنَّ', 'سَفِهَ', 'بَطِرَتْ', 'ٱهْتَدَىٰ',
  'ضَلَّ', 'ٱسْتَبَقَ', 'عَزَمَ', 'تَرَبَّصْ', 'عَرَضَ', 'أَغْنَتْ', 'جَزَىٰ', 'يَضُرَّ',
]);
export const MAFUL_MERAGUKAN = new Set(['غَيْر', 'مِثْل', 'مِثْقَال', 'قَلِيل', 'كَثِير', 'جَمِيع', 'حَلَٰل', 'حَفِيظ']);
/** Kata yang disisihkan satu per satu setelah ditinjau: lokasi -> [teks, alasan]. */
export const DITOLAK = new Map([
  ['2:147:1:2', ['حَقُّ', 'bisa mubtada, bisa khabar']],
  ['2:185:1:1', ['شَهْرُ', 'bisa mubtada, bisa khabar']],
  ['3:60:1:2', ['حَقُّ', 'bisa mubtada, bisa khabar']],
  ['4:41:12:1', ['شَهِيدًا', 'hal']],
  ['4:171:20:2', ['كَلِمَتُ', 'ma’thuf']],
  ['5:33:27:1', ['خِزْىٌ', 'mubtada yang diakhirkan']],
  ['6:73:11:1', ['قَوْلُ', 'susunannya diperselisihkan']],
  ['7:105:1:1', ['حَقِيقٌ', 'bukan mubtada']],
  ['9:22:7:1', ['أَجْرٌ', 'mubtada yang diakhirkan']],
  ['11:98:9:2', ['مَوْرُودُ', 'setelah بِئْسَ, bisa na’t']],
  ['11:99:9:2', ['مَرْفُودُ', 'setelah بِئْسَ, bisa na’t']],
  ['13:10:1:1', ['سَوَآءٌ', 'bisa khabar yang didahulukan']],
  ['18:107:10:1', ['نُزُلًا', 'bisa hal']],
  ['20:64:5:1', ['صَفًّا', 'hal']],
  ['25:41:11:1', ['رَسُولًا', 'hal']],
  ['36:37:1:2', ['ءَايَةٌ', 'bisa khabar yang didahulukan']],
  ['38:11:1:1', ['جُندٌ', 'bisa mubtada, bisa khabar']],
  ['49:11:31:2', ['فُسُوقُ', 'setelah بِئْسَ']],
  ['66:4:15:2', ['جِبْرِيلُ', 'bisa ma’thuf']],
  ['75:23:3:1', ['نَاظِرَةٌ', 'khabar, bukan mubtada']],
  ['79:27:5:2', ['سَّمَآءُ', 'bisa ma’thuf']],
  ['86:4:2:1', ['كُلُّ', 'khabarnya diperselisihkan']],
  ['86:4:6:1', ['حَافِظٌ', 'bisa mubtada yang diakhirkan']],
]);

const ayat = (p) => p.lokasi.split(':', 2).join(':');

/** Alasan susunannya tidak mendukung kedudukan itu, atau null kalau cocok. */
export function periksaSusunan(kedudukan, p, h, anak, saingan, konteks) {
  const { tetangga, urut } = konteks;
  if (kedudukan === 'mubtada') {
    const khabar = anak.filter((a) => a.label === 'Pred');
    if (khabar.length !== 1) return 'khabarnya lebih dari satu';
    const k = khabar[0].kata;
    if (k && ayat(k) !== ayat(p)) return 'pasangannya di ayat lain';
    if (k?.jenis === 'isim' && urut.get(k.lokasi) < urut.get(p.lokasi)) return 'khabarnya mendahului';
    return null;
  }
  // Token taqdir tidak bisa ditunjukkan ke pengguna.
  if (!h) return 'pasangannya tidak tertulis di ayat';
  if (ayat(h) !== ayat(p)) return 'pasangannya di ayat lain';
  const sebelum = urut.get(h.lokasi) < urut.get(p.lokasi);
  // وَأَسْلِحَتَهُمْ setelah حِذْرَهُمْ: yang diawali و atau فـ bisa jadi ma'thuf.
  if (sebelum && konteks.berAthaf(p)) return 'bisa jadi ma’thuf';
  // Dua kata berlabel sama pada satu pasangan: salah satunya bisa badal, ma'thuf, atau maf'ul kedua.
  if (saingan.length > 1) return 'labelnya lebih dari satu di pasangan yang sama';
  const { waktu, bina, jumlah, orang } = h.bentuk;
  const saudara = h.bentuk.saudara || (h.jenis === 'fiil' && SAUDARA_LAIN.has(h.lema));
  const beruntun = tetangga(p) === h;
  switch (kedudukan) {
    case 'majrur':
      if (h.kelas !== 'P') return 'pasangannya bukan huruf jar';
      return beruntun ? null : 'tidak tepat setelah pasangannya';
    case 'mudhaf-ilaih':
      if (h.jenis !== 'isim' || !h.bentuk.irab) return 'mudhafnya bukan isim mu’rab';
      if (!beruntun) return 'tidak tepat setelah pasangannya';
      if (konteks.berAl(h) || harakatAkhir(h.teks)?.tanwin) return 'mudhafnya ber-al atau bertanwin';
      return null;
    case 'fail':
    case 'naibul-fail':
      if (!waktu || waktu === 'amr') return 'pasangannya bukan fi’il madhi atau mudhari’';
      if ((bina === 'majhul') !== (kedudukan === 'naibul-fail')) return 'bentuk fi’ilnya tidak sesuai';
      if (saudara) return 'fi’ilnya saudara kana atau kada';
      if (!sebelum) return 'mendahului fi’ilnya';
      if (konteks.adaFiilAntara(h, p)) return 'ada fi’il lain di antaranya';
      if (orang !== '3' || jumlah !== 'satu') return 'fi’ilnya sudah punya dhamir pelaku';
      return null;
    case 'maful-bih':
      if (!waktu) return 'pasangannya bukan fi’il';
      if (bina === 'majhul' || saudara) return 'bentuk fi’ilnya tidak sesuai';
      if (konteks.adaFiilAntara(h, p)) return 'ada fi’il lain di antaranya';
      if (FIIL_MERAGUKAN.has(h.lema) || MAFUL_MERAGUKAN.has(p.lema)
          || (p.lema === 'حَقّ' && p.bentuk.tertentu === 'nakirah')
          || (p.lema === 'شَىْء' && h.lema === 'ظَلَمَ')) return 'fi’il atau maf’ulnya meragukan';
      // وَإِذَا رَءَا ٱلَّذِينَ ظَلَمُوا۟ ٱلْعَذَابَ: maf'ul رَءَا, bukan maf'ul ظَلَمُوا۟.
      if (konteks.dalamShilah(h)) return 'bisa jadi milik fi’il sebelum isim maushul';
      if (konteks.waktuTempat.has(p.lema)) return 'bisa jadi keterangan waktu atau tempat';
      // Mashdar yang seakar dengan fi'ilnya bisa jadi maf'ul muthlaq.
      if (p.akar === h.akar) return 'seakar dengan fi’ilnya';
      return null;
    case 'khabar':
      // مَا خَطْبُكُمْ: isim maushul tidak mungkin langsung diikuti khabar, jadi ini kata tanya.
      if (h.kelas === 'INTG' || (h.kelas === 'REL' && beruntun)) return 'mubtadanya kata tanya';
      // إِنَّكَ أَنتَ ٱلْعَلِيمُ: أَنتَ bisa mubtada, bisa juga dhamir pemisah.
      if (/^pred/i.test(konteks.label(h)) && !(h.kelas !== 'PRON' && KALIMAT.has(konteks.susunan(h)))) return 'bisa jadi setelah dhamir pemisah';
      if (h.jenis !== 'isim' || (h.bentuk.irab && h.bentuk.irab !== 'rafa')) return 'mubtadanya tidak rafa’';
      if (!sebelum) return 'mendahului mubtadanya';
      // ٱلْوَزْنُ يَوْمَئِذٍ ٱلْحَقُّ dan ذَٰلِكَ ٱلْكِتَـٰبُ: bisa na't atau badal. وَقَلِيلٌ مِّنْ عِبَادِىَ ٱلشَّكُورُ: khabarnya di depan.
      return konteks.berAl(p) && h.kelas !== 'PRON' ? 'ber-al, bisa jadi na’t atau badal' : null;
    default:
      // إِنَّمَا membatalkan amal إِنَّ.
      if (h.kelas === 'ACC' && konteks.setelah(h)?.kelas === 'PREV') return 'setelah إِنَّمَا';
      if (!sebelum) return 'mendahului pasangannya';
      // إِنِّىٓ أَنَا۠ رَبُّكَ: kata gantinya bisa pemisah, bisa juga mubtada baru.
      if (kedudukan === 'khabar-inna' && tetangga(p)?.kelas === 'PRON' && tetangga(p).peran === 'inti') return 'bisa jadi setelah dhamir pemisah';
      return null;
  }
}

const bacaBentuk = (b) => Object.fromEntries(b === '-' ? [] : b.split(';').map((x) => x.split('=')));

export const KOLOM_LOLOS = ['lokasi', 'irab', 'tanda', 'kedudukan', 'pasangan'];
export const KOLOM_SISIH = ['lokasi', 'label', 'alasan'];

/** Mengembalikan { lolos, sisih }. Setiap isim berlabel i'rab ada di salah satunya. */
export function saring(tabelPotongan, treebank) {
  const potongan = tabelPotongan.map((p) => ({ ...p, bentuk: bacaBentuk(p.bentuk) }));
  const urut = new Map(potongan.map((p, i) => [p.lokasi, i]));
  const perAsal = new Map(potongan.map((p) => [p.asal, p]));
  const perKata = new Map();
  for (const p of potongan) {
    const k = p.lokasi.slice(0, p.lokasi.lastIndexOf(':'));
    if (!perKata.has(k)) perKata.set(k, []);
    perKata.get(k).push(p);
  }
  const token = new Map();
  const perToken = new Map();
  for (const t of treebank) {
    const kata = t.asal === null ? null : perAsal.get(t.asal);
    if (kata === undefined || token.has(t.asal)) throw new Error(`Token treebank tidak cocok: ${t.asal}`);
    const simpul = { ...t, kata, anak: [] };
    if (kata) token.set(t.asal, simpul);
    perToken.set(`${t.kalimat}:${t.token}`, simpul);
  }
  if (token.size !== potongan.length) throw new Error('Jumlah token treebank berbeda dari tabel potongan');
  for (const t of perToken.values()) {
    t.simpulInduk = perToken.get(`${t.kalimat}:${t.induk}`);
    if (!t.simpulInduk) throw new Error(`Induk treebank tidak ada: ${t.kalimat}:${t.token}`);
    if (t.simpulInduk !== t) t.simpulInduk.anak.push(t);
  }
  const konteks = {
    urut,
    setelah: (p) => potongan[urut.get(p.lokasi) + 1],
    label: (p) => token.get(p.asal).label,
    susunan: (p) => token.get(p.asal).susunan,
    waktuTempat: new Set(potongan.filter((p) => KETERANGAN.has(p.kelas)).map((p) => p.lema)),
    adaFiilAntara(a, b) {
      const [awal, akhir] = [urut.get(a.lokasi), urut.get(b.lokasi)].sort((x, y) => x - y);
      return potongan.slice(awal + 1, akhir).some((p) => p.jenis === 'fiil');
    },
    /** Fi'il ini shilah dari isim maushul yang terikat ke fi'il lain. */
    dalamShilah(h) {
      let t = token.get(h.asal);
      if (t.label !== 'sub' || t.simpulInduk.kelas !== 'REL') return false;
      const lewat = new Set();
      for (t = t.simpulInduk; t.simpulInduk !== t && !lewat.has(t); t = t.simpulInduk) {
        lewat.add(t);
        if (t.simpulInduk.kata?.jenis === 'fiil') return true;
      }
      return false;
    },
    berAthaf(p) {
      const awal = p.lokasi.slice(0, p.lokasi.lastIndexOf(':'));
      return perKata.get(awal).some((q) => q.peran === 'awalan' && /^(?:CONJ|REM|SUP|RSLT|CIRC|COM)$/.test(q.kelas));
    },
    berAl: (p) => potongan[urut.get(p.lokasi) - 1]?.kelas === 'DET',
    /** Potongan tepat sebelum p dalam ayat yang sama, tanpa menghitung ال. */
    tetangga(p) {
      let i = urut.get(p.lokasi) - 1;
      if (potongan[i]?.kelas === 'DET') i -= 1;
      return potongan[i] && ayat(potongan[i]) === ayat(p) ? potongan[i] : null;
    },
  };

  const lolos = [];
  const sisih = [];
  for (const p of potongan) {
    if (p.jenis !== 'isim' || p.peran !== 'inti' || !p.bentuk.irab) continue;
    const t = token.get(p.asal);
    const nilai = () => {
      if (IRAB[t.kasus] !== p.bentuk.irab) return 'label i’rab kedua sumber berbeda';
      const kata = perKata.get(p.lokasi.slice(0, p.lokasi.lastIndexOf(':')));
      const i = kata.indexOf(p);
      if (DITOLAK.has(p.lokasi)) return `ditinjau: ${DITOLAK.get(p.lokasi)[1]}`;
      const tanda = periksaTanda(kata, i);
      if (tanda) return tanda;
      if (MABNI.has(p.lema) || SEPULUH.has(p.lema)) return 'mabni';
      if (SEPULUH.has(potongan[urut.get(p.lokasi) + 1]?.lema)) return 'mabni';
      const induk = t.simpulInduk === t ? null : t.simpulInduk;
      const { kedudukan, alasan } = bacaLabel(t, induk, t.anak);
      if (alasan) return alasan;
      if (KEDUDUKAN[kedudukan] !== p.bentuk.irab) return 'kedudukan tidak sesuai label i’rab';
      if (!ISIM.has(p.kelas) && !(KETERANGAN.has(p.kelas) && p.bentuk.irab === 'jar')) return 'jenis isimnya tidak dipakai';
      // Label pada kata yang membuka anak kalimat milik kalimatnya, bukan kata itu sendiri:
      // di ٱللَّهُ عِندَهُۥٓ أَجْرٌ, khabarnya seluruh kalimat “di sisi-Nya ada pahala”.
      if (KALIMAT.has(t.susunan)) return 'labelnya milik anak kalimat';
      const saingan = (induk?.anak ?? []).filter((a) => a.label === t.label);
      const susunan = periksaSusunan(kedudukan, p, induk?.kata, t.anak, saingan, konteks);
      if (susunan) return susunan;
      const pasangan = kedudukan === 'mubtada' ? t.anak.find((a) => a.label === 'Pred').kata : induk.kata;
      return { lokasi: p.lokasi, irab: p.bentuk.irab, tanda: TANDA[p.bentuk.irab], kedudukan, pasangan: pasangan?.lokasi ?? '-' };
    };
    const hasil = nilai();
    if (typeof hasil === 'string') sisih.push({ lokasi: p.lokasi, alasan: hasil, label: t.label });
    else lolos.push(hasil);
  }
  return { lolos, sisih };
}
