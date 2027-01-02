// Membaca semua data yang dirujuk berkas pelajaran, dan menjawab pertanyaan tentangnya.
import { readdirSync, readFileSync } from 'node:fs';
import { KOLOM_LOLOS as KOLOM_FIIL, KOLOM_SISIH as KOLOM_FIIL_SISIH } from '../irab-fiil/saring.mjs';
import { KOLOM_LOLOS, KOLOM_SISIH } from '../irab-isim/saring.mjs';
import { bacaTabel } from '../kata/periksa.mjs';
import { bacaTsv } from '../kata/tabel.mjs';

const akar = new URL('../../', import.meta.url);
export const bacaJson = (jalur) => JSON.parse(readFileSync(new URL(jalur, akar), 'utf8'));

/** Semua berkas .json di satu folder, sebagai { "2.2.json": isi }. */
export const bacaFolder = (jalur) => {
  let nama;
  try {
    nama = readdirSync(new URL(jalur, akar));
  } catch (e) {
    if (e.code === 'ENOENT') return {};
    throw e;
  }
  return Object.fromEntries(
    nama.filter((n) => n.endsWith('.json')).map((n) => [n, bacaJson(`${jalur}${n}`)]),
  );
};

/** Tulisan yang tampak sama, tetapi urutan harakat atau garis sambungnya berbeda. */
export const tampakSama = (a, b) => [a, b].map((s) => String(s).normalize('NFC').replaceAll('\u0640', '')).every((s, _, x) => s === x[0]);

/** Menyamakan ejaan istilah: "I'rab", "i’rab", dan "irab" dianggap sama. */
export const rapikanIstilah = (s) => s.toLowerCase().replace(/['’‘ʻ]/g, '').replace(/\s*\(.*?\)/g, '').trim();

/** Kerangka huruf tanpa harakat, tatweel, dan alif sambung, untuk mencocokkan kata dengan bentuk dasarnya. */
export const kerangka = (s) => s.normalize('NFD').replace(/[\p{M}\u0640\u0671]/gu, '');

export function bacaRujukan() {
  const { kata, potongan } = bacaTabel();
  const petaKata = new Map(kata.map((k) => [k.lokasi, k]));
  const kelas = new Map();
  const potonganKata = new Map();
  for (const p of potongan) {
    const lokasi = p.lokasi.slice(0, p.lokasi.lastIndexOf(':'));
    if (!kelas.has(lokasi)) {
      kelas.set(lokasi, []);
      potonganKata.set(lokasi, []);
    }
    kelas.get(lokasi).push(p.kelas);
    potonganKata.get(lokasi).push(p);
  }
  const seakar = new Map();
  for (const k of kata) seakar.set(k.akar, (seakar.get(k.akar) ?? 0) + 1);
  const kosakata = new Map(
    Object.values(bacaFolder('data/kosakata/')).flatMap((b) => b.kata.map((k) => [k.id, k])),
  );
  const kurikulum = bacaJson('kurikulum/kurikulum.json');
  const bentuk = bacaJson('data/materi/bentuk.json');
  return {
    kata: petaKata,
    kelas,
    potongan: potonganKata,
    // Kedudukan isim yang lolos saringan, menurut lokasi katanya. Lihat alat/irab-isim/README.md.
    irab: new Map(
      bacaTsv(readFileSync(new URL('data/olahan/irab-isim.tsv', akar), 'utf8'), KOLOM_LOLOS).map((i) => [i.lokasi.slice(0, i.lokasi.lastIndexOf(':')), i]),
    ),
    // Label treebank untuk isim yang tidak lolos saringan, misalnya Adj untuk sifat.
    label: new Map(
      bacaTsv(readFileSync(new URL('data/olahan/irab-isim-disisihkan.tsv', akar), 'utf8'), KOLOM_SISIH).map((i) => [i.lokasi.slice(0, i.lokasi.lastIndexOf(':')), i.label]),
    ),
    // Mudhari' yang lolos saringan. Lihat alat/irab-fiil/README.md.
    irabFiil: new Map(
      bacaTsv(readFileSync(new URL('data/olahan/irab-fiil.tsv', akar), 'utf8'), KOLOM_FIIL).map((i) => [i.lokasi.slice(0, i.lokasi.lastIndexOf(':')), i]),
    ),
    // Label dan alasan untuk mudhari' yang tidak lolos, misalnya fi'il syarat.
    sisihFiil: new Map(
      bacaTsv(readFileSync(new URL('data/olahan/irab-fiil-disisihkan.tsv', akar), 'utf8'), KOLOM_FIIL_SISIH).map((i) => [i.lokasi.slice(0, i.lokasi.lastIndexOf(':')), i]),
    ),
    // Banyaknya kata untuk setiap akar.
    seakar,
    // Kata yang diawali huruf seperti بِـ atau وَ. ال tidak dihitung.
    diawaliHuruf: new Set(
      potongan
        .filter((p) => p.peran === 'awalan' && p.jenis === 'huruf' && p.kelas !== 'DET')
        .map((p) => p.lokasi.split(':').slice(0, 3).join(':')),
    ),
    kosakata,
    kurikulum,
    urutan: new Map(kurikulum.pelajaran.map((p, i) => [p.id, i])),
    // Semua tulisan Arab berharakat yang boleh muncul di dalam kalimat. Potongan fi'il
    // tidak ikut, karena tanpa akhirannya sering bukan kata, misalnya أَلْقُ dari أَلْقُوا۟.
    tulisan: new Set([
      ...kata.map((k) => k.teks),
      ...potongan.filter((p) => p.peran !== 'inti' || p.jenis !== 'fiil').map((p) => p.teks),
      ...[...kosakata.values()].map((k) => k.ar),
      // Ta' sukun di akhir fi'il, misalnya تَبَّتْ. Di data ia menyatu dengan fi'ilnya, jadi tidak punya potongan sendiri.
      'تْ',
      // Nama wazan, misalnya أَفْعَلَ. Ini pola, bukan contoh kata, jadi boleh disebut di semua kalimat.
      ...Object.keys(bentuk.wazan ?? {}),
    ]),
    arti: bacaJson('data/arti/arti-ayat.json').ayat,
    bentuk,
    istilah: bacaJson('data/materi/istilah.json'),
    syarat: bacaJson('data/materi/syarat.json'),
    surah: bacaJson('data/materi/surah.json'),
    jalur: bacaJson('data/materi/jalur.json'),
    latihan: bacaJson('data/materi/latihan.json'),
  };
}

/** "1:1", "1:1:2", atau "1:1:2-4" menjadi daftar kata di tabel. null kalau salah tulis atau tidak ada. */
export function kataDi(lokasi, { kata }) {
  const m = /^(\d+:\d+)(?::(\d+)(?:-(\d+))?)?$/.exec(lokasi ?? '');
  if (!m) return null;
  const hasil = [];
  const awal = Number(m[2] ?? 1);
  const akhir = m[2] ? Number(m[3] ?? m[2]) : Infinity;
  for (let i = awal; i <= akhir; i++) {
    const k = kata.get(`${m[1]}:${i}`);
    if (!k) {
      if (akhir === Infinity) break;
      return null;
    }
    hasil.push(k);
  }
  return hasil.length ? hasil : null;
}

// Syarat isim yang dilihat dari potongan katanya, karena tidak disebut di kolom bentuk.
const inti = (potongan) => potongan.filter((p) => p.peran === 'inti');
const ISIM = {
  // Kata ganti yang berdiri sendiri. Pada لَهُمْ dan عَلَيْهِ, kata gantinya menempel di huruf jar.
  dhamir: (p) => inti(p).some((x) => x.kelas === 'PRON') && !p.some((x) => x.peran === 'awalan' && x.kelas === 'P'),
  // Isim yang ditempeli kata ganti milik. Pada رَبِّ, "ku" ada tetapi tidak ditulis, jadi tidak dipakai di soal.
  milik: (p) => {
    const akhiran = p.filter((x) => x.peran === 'akhiran' && x.kelas === 'PRON');
    if (!akhiran.length || !inti(p).every((x) => x.jenis === 'isim' && x.kelas !== 'PRON')) return false;
    return akhiran.some((x) => x.teks) ? true : null;
  },
  // Kata tunjuk untuk benda atau orang. هُنَا berarti di sini dan diajarkan sendiri, jadi tidak dipakai di soal.
  isyarah: (p) => {
    const tunjuk = inti(p).filter((x) => x.kelas === 'DEM');
    return tunjuk.length ? (tunjuk.some((x) => x.bentuk !== '-') ? true : null) : false;
  },
  // Kata “yang”. مَن untuk “siapa saja yang” mirip artinya, jadi tidak dipakai di soal.
  maushul: (p) => adaKelas(p, 'REL') || (adaKelas(p, 'COND') ? null : false),
  // Kata tanya yang termasuk isim. هَلْ dan أَ adalah huruf, lihat `huruf=istifham`.
  istifham: (p) => adaKelas(p, 'INTG'),
};

// Isim yang mu'rab atau mabni menurut kelasnya. `ragu` untuk kelas yang sebagian mabni, misalnya إِذَا dan حَيْثُ.
const MABNI = ['PRON', 'DEM', 'REL', 'INTG'];
const MURAB = ['N', 'PN', 'ADJ'];

/**
 * Isim mabni: kata ganti yang berdiri sendiri, kata tunjuk, “yang”, dan kata tanya. null untuk tulisan yang juga
 * berisi kata ganti menempel, bentuk untuk dua (هَـٰذَانِ), أَيّ, dan kelas yang meragukan.
 */
function isimMabni(potongan) {
  const pokok = inti(potongan);
  const akhiran = akhiranDhamir(potongan);
  if (pokok.length !== 1) return null;
  const [p] = pokok;
  // Akhiran pelaku, misalnya ـُونَ, sudah diajarkan sebagai bentuk fi'ilnya.
  if (akhiran.length && !(p.jenis === 'fiil' && akhiran.length === 1 && letakPelaku(p, akhiran) === 0)) return null;
  if (p.jenis !== 'isim') return false;
  if (MURAB.includes(p.kelas)) return p.bentuk.includes('irab=') ? false : null;
  if (!MABNI.includes(p.kelas) || /jumlah=dua/.test(p.bentuk) || potongan.some(hurufJarMenempel)) return null;
  // أَيّ mu'rab, dan هُنَا tidak dipakai di soal kata tunjuk.
  if (/^[أا]َىّ|^أَي/u.test(p.teks) && p.kelas === 'INTG') return null;
  return p.kelas === 'DEM' && p.bentuk === '-' ? null : true;
}
const adaKelas = (potongan, kelas) => inti(potongan).some((p) => p.jenis === 'isim' && p.kelas === kelas);

const potonganLema = (k, r, lema) => inti(r.potongan.get(k.lokasi)).some((p) => p.jenis === 'huruf' && p.lema === lema);
/** قَدْ atau سَوْفَ, yang membuat kata sesudahnya pasti fi'il. */
const penandaFiil = (k, r) => potonganLema(k, r, 'قَد') || potonganLema(k, r, 'سَوْف');

/**
 * Tanda fi'il yang terlihat di kata itu sendiri: سَـ yang berarti akan, atau ta' sukun di akhirnya. null kalau
 * tandanya cuma ada di kata sebelumnya, atau ta'-nya tidak lagi sukun di akhir kata.
 */
function bertandaFiil(k, r) {
  const potongan = r.potongan.get(k.lokasi);
  const fiil = inti(potongan).filter((p) => p.jenis === 'fiil');
  if (!fiil.length) return penandaFiil(k, r) ? null : false;
  if (potongan.some((p) => p.peran === 'awalan' && p.kelas === 'FUT')) return true;
  if (/waktu=madhi;.*orang=3;jins=pr;jumlah=satu/.test(fiil[0].bentuk)) return /ت\u0652$/u.test(k.teks) ? true : null;
  const [surah, ayat, nomor] = k.lokasi.split(':');
  const sebelum = r.kata.get(`${surah}:${ayat}:${nomor - 1}`);
  return sebelum && penandaFiil(sebelum, r) ? null : false;
}

/** Syarat yang tandanya boleh berada di kata sebelumnya, jadi pilihannya boleh dua kata: قَدْ أَفْلَحَ. */
const FRASA = {
  // مَا saja belum jelas artinya. Kata sesudahnya yang membedakan مَا وَدَّعَكَ dari مَا تَعْبُدُونَ.
  'huruf=nafi': (kata, r) => gabung(kata.map((k) => penuhi('huruf=nafi', k, r))),
  'susunan=idhafah': ([a, b], r) => idhafah(a, b, r),
  'susunan=naat': ([a, b], r) => naatManut(a, b, r),
  'tempat=jar': ([a, b], r) => tempatSetelah(a, b, r),
  'susunan=ismiyyah': ([a, b], r) => ismiyyah(a, b, r),
  'susunan=mubtada-khabar': ([a, b], r) => mubtadaKhabar(a, b, r),
  'susunan=khabar-dulu': ([a, b], r) => khabarDulu(a, b, r),
  'susunan=fail': ([a, b], r) => fiilBersama('fail', a, b, r),
  'susunan=maful-bih': ([a, b], r) => (objekDulu(a, b, r) ? true : fiilBersama('maful-bih', a, b, r)),
  'susunan=naibul-fail': ([a, b], r) => fiilBersama('naibul-fail', a, b, r),
  'susunan=khabar-kana': ([a, b], r) => fiilBersama('khabar-kana', a, b, r),
  'susunan=isim-inna': ([a, b], r) => innaBersama(a, b, r),
  'susunan=dua-maful': ([a, b], r) => duaMaful(a, b, r),
  'susunan=athaf': ([a, b], r) => mathufBersama(a, b, r),
  'fiil=nashab': (kata, r) => amilBersama('nashab', kata, r),
  'fiil=jazm': (kata, r) => amilBersama('jazm', kata, r),
  'susunan=syarat': ([a, b], r) => syaratBersama(a, b, r),
  'nashab=kasrah': ([, b], r) => nashabKasrah(b, r),
  'isim=adad': (kata, r) => gabung(kata.map((k) => bilangan(k, r))),
  'fiil=tanda': ([a, b], r) => (penandaFiil(a, r) && b.jenis === 'fiil' ? true : gabung([a, b].map((k) => bertandaFiil(k, r)))),
};

/**
 * Kedudukan di Tahap 10 dan labelnya di treebank. Semuanya nashab, kecuali munada yang bisa mabni, serta taukid dan badal
 * yang mengikuti kata sebelumnya. Treebank memakai `link` untuk zharaf, dan kadang keliru, misalnya مَكَانًا di 19:57:2
 * yang berlabel Spec. Jadi kuncinya tetap dibaca satu per satu.
 */
const PELENGKAP = {
  'maful-muthlaq': { label: 'cog', nashab: true },
  zharaf: { label: 'link', nashab: true },
  hal: { label: 'circ', nashab: true },
  tamyiz: { label: 'Spec', nashab: true },
  'maful-liajlih': { label: 'prp', nashab: true },
  mustatsna: { label: 'exp', nashab: true },
  'isim-la': { label: 'subj <<la>>', nashab: true },
  munada: { label: 'voc' },
  taukid: { label: 'emph' },
  badal: { label: 'App' },
};
// Supaya jelas siapa yang dikenai atau dijelaskan, pilihannya boleh dua kata: مِنْهَا خَآئِفًا.
for (const nilai of Object.keys(PELENGKAP)) FRASA[`isim=${nilai}`] = (kata, r) => gabung(kata.map((k) => berpelengkap(nilai, k, r)));

// Kata penguat di al-Ajurrumiyyah. Sumber juga memberi label emph ke وَٰحِد, yang sebenarnya sifat.
const PENGUAT = /^(كُلّ|أَجْمَع|نَفْس|عَيْن)/u;

/** Isim yang berkedudukan `nilai`, salah satu dari `PELENGKAP`. null kalau label atau i'rabnya tidak jelas. */
function berpelengkap(nilai, k, r) {
  const { label, nashab } = PELENGKAP[nilai];
  const isim = inti(r.potongan.get(k.lokasi)).filter((p) => p.jenis === 'isim');
  if (!isim.length) return false;
  const milik = r.label.get(k.lokasi);
  // أَجْمَعُونَ selalu menguatkan, walaupun sumber kadang memberinya label lain, misalnya di 15:30.
  if (nilai === 'taukid' && isim[0].lema.startsWith('أَجْمَع')) return true;
  if (milik === label) {
    if (isim.length > 1 || (nashab && !isim[0].bentuk.includes('irab=nashab'))) return null;
    return nilai === 'taukid' && !PENGUAT.test(isim[0].lema) ? null : true;
  }
  if (r.irab.has(k.lokasi) || (nashab && isim.every((p) => /irab=(rafa|jar)/.test(p.bentuk)))) return false;
  // Kata ganti, “yang”, dan kata tunjuk tidak dipakai kalau bisa dikecualikan atau menjadi badal.
  if (isim.every((p) => MABNI.includes(p.kelas))) return ['mustatsna', 'badal', 'zharaf'].includes(nilai) && !isim.every((p) => p.kelas === 'PRON') ? null : false;
  const jelas = ['Adj', ...BUKAN_SIFAT, ...Object.values(PELENGKAP).map((x) => x.label)];
  return jelas.includes(milik) || /^(subj|pred)/.test(milik ?? '') || (milik === 'conj' && !nashab) ? false : null;
}

// Bilangan pokok. Yang menyatakan urutan, misalnya ثَالِث, dan pecahan, misalnya ثُلُث, tidak termasuk.
const BILANGAN = /^(وَٰحِدَة?|إِحْدَى|ٱثْن(َت)?َيْن|ثَلَٰثَ?ة?|ثَلَٰثِين|أَرْبَعَ?ة?|أَرْبَعِين|خَمْسَة|خَمْسِين|سِتَّة|سِتِّين|سَبْعَ?ة?|سَبْعِين|سَبْعُون|ثَمَٰنِى|ثَمَٰنِيَة|ثَمَٰنِين|تِسْعَ?ة?|تِسْعُون|عَشَرَ?ة?|عَشْرَ?ة?|عِشْرُون|مِا۟?ئَة|أَلْف)$/u;
/** Kata bilangan. null untuk kata lain yang seakar dengan bilangan, misalnya أَحَد dan رُبُع. */
function bilangan(k, r) {
  const isim = inti(r.potongan.get(k.lokasi)).filter((p) => p.jenis === 'isim');
  if (isim.some((p) => BILANGAN.test(p.lema.normalize('NFC').replace(/\u0640/gu, '')))) return true;
  return isim.some((p) => /^(و ح د|ء ح د|ث ن ي|ث ل ث|ر ب ع|خ م س|س ت ت|س د س|س ب ع|ث م ن|ت س ع|ع ش ر|م ء ي|ء ل ف)$/.test(p.akar)) ? null : false;
}

/**
 * Dua kata berurutan yang menjadi mudhaf dan mudhaf ilaih, dari isim yang lolos saringan. false kalau kata pertamanya
 * bukan isim atau bertanwin, atau kata keduanya jelas bukan mudhaf ilaih. Selain itu null.
 */
function idhafah(a, b, r) {
  const i = r.irab.get(b.lokasi);
  if (i?.kedudukan === 'mudhaf-ilaih') return i.pasangan.startsWith(`${a.lokasi}:`) ? true : null;
  const irab = inti(r.potongan.get(b.lokasi)).map((p) => /irab=(\w+)/.exec(p.bentuk)?.[1]);
  const bukan = i || a.jenis !== 'isim' || /[\u064B-\u064D]/.test(a.teks) || (irab.length === 1 && ['rafa', 'nashab'].includes(irab[0]));
  return bukan ? false : null;
}

const beral = (k, r) => r.potongan.get(k.lokasi).some((p) => p.kelas === 'DET');
// Isim dengan label ini jelas bukan sifat. App (badal) dan conj (ma'thuf) tidak dipakai, karena bisa mengikuti sifat.
const BUKAN_SIFAT = ['Subj', 'Obj', 'Pred', 'Pass', 'gen', 'Poss'];

/** Kata sebelum [k] di ayat yang sama. */
function sebelum(k, r) {
  const [surah, ayat, nomor] = k.lokasi.split(':');
  return r.kata.get(`${surah}:${ayat}:${nomor - 1}`);
}

/**
 * Man'ut dan na'atnya yang bersebelahan: kata kedua berlabel Adj, serta i'rab dan ال-nya sama dengan kata pertama.
 * false untuk idhafah dan pasangan lain yang kata keduanya jelas bukan sifat.
 */
function naatManut(a, b, r) {
  if (r.label.get(b.lokasi) !== 'Adj') return isimNaat(b, r);
  const [x, y] = [a, b].map((k) => isimTunggal(k, r));
  // Dua sifat berurutan, misalnya سَمِيعٌۢ بَصِيرٌ, bukan man'ut dan na'atnya.
  return x?.irab && x.kelas !== 'ADJ' && x.irab === y?.irab && beral(a, r) === beral(b, r) && !x.akhiran.length ? true : null;
}

/** Na'at yang tepat sesudah man'utnya. null kalau ada kata lain di antaranya, atau labelnya tidak jelas. */
function isimNaat(k, r) {
  const label = r.label.get(k.lokasi);
  if (label === 'Adj') {
    const a = sebelum(k, r);
    return a && naatManut(a, k, r) ? true : null;
  }
  const isim = inti(r.potongan.get(k.lokasi)).filter((p) => p.jenis === 'isim');
  if (r.irab.has(k.lokasi) || BUKAN_SIFAT.includes(label) || !isim.length) return false;
  // Kata tunjuk dan “yang” bisa menjadi sifat.
  return isim.every((p) => ['PRON', 'INTG'].includes(p.kelas)) ? false : null;
}

/**
 * Kata ganti yang menempel di tempat jar: milik di belakang isim, atau di belakang huruf jar. Isim mu'rab tidak
 * mahalli. Kata mabni yang berdiri sendiri baru jelas tempatnya dari kata sebelumnya, lihat `tempatSetelah`.
 */
function tempatJar(k, r) {
  const potongan = r.potongan.get(k.lokasi);
  const [p, ...lain] = inti(potongan);
  if (lain.length || !p) return null;
  const akhiran = akhiranDhamir(potongan);
  if (akhiran.some((x) => !x.teks)) return null;
  if (p.kelas === 'PRON') return potongan.some(hurufJarMenempel) ? true : false;
  if (p.jenis === 'isim' && !MURAB.includes(p.kelas)) return null;
  if (!akhiran.length) return false;
  if (p.jenis === 'fiil') return false;
  // إِنَّ menashabkan kata gantinya. Huruf lain tidak dipakai.
  if (p.jenis === 'huruf') return p.kelas === 'P' ? true : p.kelas === 'ACC' ? false : null;
  return true;
}

const TANWIN = /[\u064B-\u064D]/u;

const kedudukan = (k, r) => r.irab.get(k.lokasi)?.kedudukan;
const mudhafAtauNaat = (a, b, r) => idhafah(a, b, r) === true || naatManut(a, b, r) === true;
/** Pembuka kalimat fi'liyyah: fi'il, قَدْ dan سَوْفَ sebelum fi'il, atau إِيَّاكَ yang dipindah ke depan fi'ilnya. */
function bukaFiil(a, b, r) {
  const pokok = inti(r.potongan.get(a.lokasi));
  if (pokok.length === 1 && pokok[0].jenis === 'fiil') return true;
  if (b.jenis !== 'fiil') return false;
  return penandaFiil(a, r) || (pokok.length === 1 && pokok[0].kelas === 'PRON' && polos(pokok[0].teks).startsWith('إِي'));
}
/** Huruf jar yang berdiri sendiri dengan majrurnya: مِنْ عَلَقٍ. */
const jarMajrur = (a, b, r) => r.potongan.get(a.lokasi).every((p) => hurufBertugas('jar', p)) && kedudukan(b, r) === 'majrur';

/** Mubtada dan khabarnya yang berupa satu kata dan bersebelahan, dari isim yang lolos saringan. null kalau tidak jelas. */
function mubtadaKhabar(a, b, r) {
  const i = r.irab.get(b.lokasi);
  if (i?.kedudukan === 'khabar') return i.pasangan.startsWith(`${a.lokasi}:`) ? true : null;
  return bukaFiil(a, b, r) || jarMajrur(a, b, r) || mudhafAtauNaat(a, b, r) ? false : null;
}

/** Diawali وَ, فَـ, atau huruf lain yang memulai bagian baru. ال, سَـ, dan huruf jar tidak dihitung. */
const menyambung = (potongan) => potongan.some((p) => p.peran === 'awalan' && !['DET', 'FUT', 'P'].includes(p.kelas));

/** Dua kata pembuka jumlah ismiyyah. false hanya untuk pembuka fi'liyyah, karena frasa lain bukan kalimat. */
function ismiyyah(a, b, r) {
  if (mubtadaKhabar(a, b, r)) return true;
  if (bukaFiil(a, b, r)) return false;
  const i = r.irab.get(a.lokasi);
  // Mubtada nakirah biasanya di belakang khabarnya, jadi kata sesudahnya belum tentu khabar. وَيْلٌ boleh di depan.
  if (i?.kedudukan !== 'mubtada' || (i.pasangan !== '-' && !i.pasangan.startsWith(`${b.lokasi}:`)) || (TANWIN.test(a.teks) && !isimTunggal(a, r)?.lema.startsWith('وَيْل'))) return null;
  // Di فَلِأُمِّهِ ٱلسُّدُسُ مِمَّا, khabarnya sudah disebut di depan.
  const depan = sebelum(a, r);
  if (depan && khabarDulu(depan, a, r)) return null;
  const potongan = r.potongan.get(b.lokasi);
  return inti(potongan)[0].jenis === 'fiil' ? (menyambung(potongan) ? null : true) : potongan[0].kelas === 'P' ? true : null;
}

/** Khabar di depan mubtadanya: فِيهَا عَيْنٌ, وَلَهُمْ عَذَابٌ. Huruf jar dan isimnya harus menjadi satu tulisan. */
function khabarDulu(a, b, r) {
  const [depan, belakang] = [a, b].map((k) => r.potongan.get(k.lokasi));
  const i = r.irab.get(b.lokasi);
  if (i?.kedudukan === 'mubtada' && i.pasangan === '-' && !menyambung(belakang)) {
    // Di بِهِۦ كُلٌّ 3:7, huruf jarnya milik fi'il sebelumnya.
    if (/^كُلّ/u.test(isimTunggal(b, r).lema)) return null;
    const [p, ...lain] = inti(depan);
    const ganti = akhiranDhamir(depan).length > 0;
    if (lain.length || !p) return null;
    // Isim sesudah huruf jar lain sering milik kata sebelumnya, misalnya بِرَبِّهِمْ, jadi hanya لِـ yang dipakai.
    const huruf = depan.find(hurufJarMenempel);
    const isim = huruf?.teks.startsWith('لِ') && MURAB.includes(p.kelas) && !ganti;
    return (p.kelas === 'P' && ganti) || (huruf && p.kelas === 'PRON') || isim ? true : null;
  }
  return ismiyyah(a, b, r) !== null || jarMajrur(a, b, r) || mudhafAtauNaat(a, b, r) ? false : null;
}

/** Mubtada yang berupa isim mu'rab. false untuk kata yang jelas bukan, misalnya fi'il dan isim yang jar. */
function isimMubtada(k, r) {
  const i = r.irab.get(k.lokasi);
  if (i) return i.kedudukan === 'mubtada';
  const potongan = r.potongan.get(k.lokasi);
  const isim = inti(potongan).filter((p) => p.jenis === 'isim');
  if (!isim.length || potongan.some(hurufJarMenempel)) return false;
  if (isim.some((p) => !MURAB.includes(p.kelas))) {
    const a = sebelum(k, r);
    return a && r.potongan.get(a.lokasi).every((p) => hurufBertugas('jar', p)) ? false : null;
  }
  // Label Pred juga dipakai sumber untuk sebagian mubtada, misalnya دِينُكُمْ di 109:6.
  return ['Adj', ...BUKAN_SIFAT].filter((x) => x !== 'Pred').includes(r.label.get(k.lokasi)) ? false : null;
}
/** Kata ganti yang menempel di fi'il, sebagai pelaku atau yang dikenai: دَخَلُوا۟, جَآءَهُمُ. */
const fiilBertempelan = (k, r) => inti(r.potongan.get(k.lokasi)).some((p) => p.jenis === 'fiil') && akhiranDhamir(r.potongan.get(k.lokasi)).length > 0;
/** إِيَّاكَ tepat sebelum fi'ilnya: إِيَّاكَ نَعْبُدُ. */
const objekDulu = (a, b, r) => b?.jenis === 'fiil' && inti(r.potongan.get(a.lokasi)).every((p) => p.kelas === 'PRON' && polos(p.teks).startsWith('إِي'));
/** Jamak muannats salim yang nashab karena dikenai. Tandanya kasrah, jadi sumber menyisihkannya. */
const dikenaiKasrah = (k, r) => r.label.get(k.lokasi) === 'Obj' && nashabKasrah(k, r) === true;

// Kedudukan isim yang ditentukan fi'il sebelumnya. كَانَ dan saudaranya juga fi'il.
const DARI_FIIL = ['fail', 'maful-bih', 'naibul-fail', 'isim-kana', 'khabar-kana'];
/** Na'ibul fa'il yang fi'ilnya tidak terbukti majhul dari harakatnya, karena label majhul di sumber kadang keliru. */
const naibRagu = (i, r) => i.kedudukan === 'naibul-fail' && berbina('majhul', r.kata.get(i.pasangan.slice(0, i.pasangan.lastIndexOf(':'))), r) !== true;

/**
 * Fi'il dan isim tepat sesudahnya, yang berkedudukan `nilai`, misalnya `fail` atau `maful-bih`. false untuk frasa yang
 * kata keduanya jelas berkedudukan lain. null kalau fi'ilnya juga ditempeli kata ganti, karena fa'il atau maf'ul bihnya
 * bisa di sana, dan untuk isim كَانَ kalau yang ditanya fa'il, karena sebagian kitab menyebutnya begitu juga.
 */
function fiilBersama(nilai, a, b, r) {
  const i = r.irab.get(b.lokasi);
  const fiil = inti(r.potongan.get(a.lokasi)).every((p) => p.jenis === 'fiil');
  if (i && naibRagu(i, r)) return null;
  if (fiil && i?.kedudukan === nilai && i.pasangan.startsWith(`${a.lokasi}:`)) return true;
  if (fiil && nilai === 'maful-bih' && dikenaiKasrah(b, r)) return true;
  if ([a, b].some((k) => fiilBertempelan(k, r))) return null;
  if (nilai === 'fail' && i?.kedudukan === 'isim-kana') return null;
  if (fiil) return DARI_FIIL.includes(i?.kedudukan) && i.pasangan.startsWith(`${a.lokasi}:`) ? false : null;
  return ismiyyah(a, b, r) || jarMajrur(a, b, r) || mudhafAtauNaat(a, b, r) ? false : null;
}

/** Isim yang berkedudukan `nilai`, salah satu dari `DARI_FIIL`. null untuk kata ganti, isim mabni, dan isim yang labelnya tidak jelas. */
function isimBerkedudukan(nilai, k, r) {
  const i = r.irab.get(k.lokasi);
  if (i) return naibRagu(i, r) ? null : i.kedudukan === nilai;
  if (fiilBertempelan(k, r)) return null;
  const potongan = r.potongan.get(k.lokasi);
  const isim = potongan.filter((p) => p.jenis === 'isim');
  if (!isim.length || potongan.some(hurufJarMenempel)) return false;
  if (dikenaiKasrah(k, r)) return nilai === 'maful-bih';
  if (inti(potongan).every((p) => p.jenis === 'huruf')) return inti(potongan).every((p) => p.kelas === 'P') ? false : null;
  const [surah, ayat, nomor] = k.lokasi.split(':');
  if (objekDulu(k, r.kata.get(`${surah}:${ayat}:${Number(nomor) + 1}`), r)) return nilai === 'maful-bih';
  if (inti(potongan).some((p) => !MURAB.includes(p.kelas))) return null;
  // Sifat, mudhaf ilaih, dan isim yang jar jelas bukan salah satunya.
  return ['Adj', 'gen', 'Poss'].includes(r.label.get(k.lokasi)) || /irab=jar/.test(inti(potongan)[0].bentuk) ? false : null;
}

const berlabel = (k, r, label) => r.label.get(k.lokasi) === label;
/** Huruf pembuka yang bekerja seperti إِنَّ. Di إِنَّمَا, مَا menghentikan kerjanya. */
const hurufInna = (k, r) => inti(r.potongan.get(k.lokasi)).some((p) => p.kelas === 'ACC');
const innama = (k, r) => r.potongan.get(k.lokasi).some((p) => p.kelas === 'PREV');

/** إِنَّ atau saudaranya dan isimnya yang tepat sesudahnya. null kalau isimnya kata ganti yang menempel atau ada di belakang. */
function innaBersama(a, b, r) {
  const i = r.irab.get(b.lokasi);
  if (i?.kedudukan === 'isim-inna') return i.pasangan.startsWith(`${a.lokasi}:`) && hurufInna(a, r) ? true : null;
  if (innama(a, r)) return false;
  if (hurufInna(a, r)) return null;
  // إِنْ yang berarti jika masuk ke fi'il.
  if (b.jenis === 'fiil') return false;
  const jelas = ['fail', 'maful-bih', 'naibul-fail', 'isim-kana', 'khabar-kana', 'mubtada', 'khabar', 'khabar-inna', 'majrur', 'mudhaf-ilaih'];
  return jelas.includes(i?.kedudukan) ? false : null;
}

/** Isim إِنَّ. null untuk إِنَّهُۥ, yang isimnya menempel, dan untuk isim nashab yang labelnya tidak jelas. */
function isimInna(k, r) {
  const i = r.irab.get(k.lokasi);
  if (i) return i.kedudukan === 'isim-inna';
  const potongan = r.potongan.get(k.lokasi);
  const pokok = inti(potongan);
  if (hurufInna(k, r)) return potongan.some((p) => p.jenis === 'isim') ? null : false;
  const isim = pokok.filter((p) => p.jenis === 'isim');
  if (!isim.length || potongan.some(hurufJarMenempel)) return false;
  // هُوَ dan kata ganti lain yang berdiri sendiri bukan untuk nashab.
  if (isim.every((p) => p.kelas === 'PRON')) return polos(isim[0].teks).startsWith('إِي') ? null : false;
  return isim.every((p) => /irab=(rafa|jar)/.test(p.bentuk)) ? false : null;
}

/**
 * Dua isim nashab bersebelahan yang asalnya mubtada dan khabar: ٱلَّيْلَ لِبَاسًا. Sumber melabeli keduanya Obj, dan fi'il
 * terdekat sebelumnya harus ada di `ganda` di syarat.json, menurut daftar di al-Ajurrumiyyah. أَعْطَىٰ tidak termasuk,
 * karena dua yang dikenainya bukan mubtada dan khabar.
 */
function duaMaful(a, b, r) {
  const [x, y] = [a, b].map((k) => isimTunggal(k, r));
  const nashab = x?.irab === 'nashab' && y?.irab === 'nashab';
  if (nashab && berlabel(b, r, 'Obj') && !menyambung(r.potongan.get(a.lokasi)) && !menyambung(r.potongan.get(b.lokasi))) {
    let f = sebelum(a, r);
    while (f && f.jenis !== 'fiil') f = sebelum(f, r);
    const fiil = f && inti(r.potongan.get(f.lokasi))[0];
    return berlabel(a, r, 'Obj') && r.syarat.syarat['susunan=dua-maful'].ganda.includes(fiil?.lema) ? true : null;
  }
  // Di وَوَجَدَكَ ضَآلًّا, yang pertama kata ganti yang menempel.
  if (berobjek(a, r) !== false) return null;
  if (mudhafAtauNaat(a, b, r) || bukaFiil(a, b, r) || jarMajrur(a, b, r)) return false;
  // Salah satunya jelas tidak nashab, misalnya isim كَانَ atau khabar إِنَّ.
  return [x, y].some((p) => ['rafa', 'jar'].includes(p?.irab)) ? false : null;
}

/** Yang kedua dari `duaMaful`, untuk latihan buru. null untuk isim nashab lain yang labelnya tidak jelas. */
function mafulKedua(k, r) {
  if (inti(r.potongan.get(k.lokasi)).every((p) => p.jenis === 'fiil')) return false;
  const a = sebelum(k, r);
  if (a && a.jenis === 'isim' && duaMaful(a, k, r)) return true;
  if (r.irab.has(k.lokasi)) return false;
  const [surah, ayat, nomor] = k.lokasi.split(':');
  const b = r.kata.get(`${surah}:${ayat}:${Number(nomor) + 1}`);
  if (b && b.jenis === 'isim' && duaMaful(k, b, r)) return false;
  const isim = inti(r.potongan.get(k.lokasi)).filter((p) => p.jenis === 'isim');
  if (!isim.length || r.potongan.get(k.lokasi).some(hurufJarMenempel)) return false;
  return isim.every((p) => /irab=(rafa|jar)/.test(p.bentuk)) ? false : null;
}

/** Ma'thuf menurut label sumber. null untuk wawu sumpah dan isim berawalan وَ atau فَـ yang labelnya tidak jelas. */
function isimMathuf(k, r) {
  const potongan = r.potongan.get(k.lokasi);
  const isim = inti(potongan).filter((p) => p.jenis === 'isim');
  const athaf = potongan.some((p) => p.peran === 'awalan' && hurufBertugas('athaf', p));
  if (berlabel(k, r, 'conj')) return athaf && isim.length && isim.every((p) => MURAB.includes(p.kelas)) ? true : null;
  if (!isim.length) return menyambung(potongan) || potongan.some((p) => p.jenis === 'huruf' && hurufBertugas('athaf', p)) ? (potongan.some((p) => p.jenis === 'fiil') ? null : false) : false;
  if (potongan.some(sumpah)) return false;
  // Tanpa huruf yang menempel, kata sebelumnya bisa أَوْ atau ثُمَّ.
  const a = sebelum(k, r);
  const terpisah = a && r.potongan.get(a.lokasi).some((p) => p.peran === 'inti' && hurufBertugas('athaf', p));
  return athaf || menyambung(potongan) || terpisah ? null : false;
}

/** Harakat akhirnya tampak dan hanya punya satu arti, jadi bukan maqshur, ghairu munsharif, atau tanda berupa huruf. */
const harakatJelas = (k, { irab }) => ({ rafa: /[\u064F\u064C]$/u, nashab: /\u064Bا$|\u0671ل.*\u064E$/u, jar: /[\u0650\u064D]$/u })[irab].test(k.teks.normalize('NFC'));

/**
 * Ma'thuf dan kata tepat sebelumnya, kalau itu yang diikutinya: ٱلشِّتَآءِ وَٱلصَّيْفِ. false kalau i'rab keduanya berbeda,
 * misalnya ٱللَّهِ وَٱلْفَتْحُ, atau kata keduanya jelas bukan ma'thuf.
 */
function mathufBersama(a, b, r) {
  const ma = isimMathuf(b, r);
  if (ma === null) return null;
  if (ma) {
    const [x, y] = [a, b].map((k) => isimTunggal(k, r));
    if (!x?.irab || !y?.irab || x.akhiran.length) return null;
    if (x.irab === y.irab) return true;
    return harakatJelas(a, x) && harakatJelas(b, y) ? false : null;
  }
  return mudhafAtauNaat(a, b, r) || jarMajrur(a, b, r) || bukaFiil(a, b, r) || ismiyyah(a, b, r) ? false : null;
}

/**
 * Mudhari' yang nashab atau jazm, hanya dari yang lolos saringan. Madhi, amr, isim, dan huruf tidak pernah nashab sebagai
 * mudhari'. null untuk amr kalau yang dicari jazm, karena al-Ajurrumiyyah menyebut amr selalu jazm.
 */
function mudhariBerirab(nilai, k, r) {
  const fiil = inti(r.potongan.get(k.lokasi)).filter((p) => p.jenis === 'fiil');
  if (!fiil.length) return false;
  if (fiil.length > 1) return null;
  if (!fiil[0].bentuk.includes('waktu=mudhari')) return nilai === 'jazm' && fiil[0].bentuk.includes('waktu=amr') ? null : false;
  const i = r.irabFiil.get(k.lokasi);
  return i ? i.irab === nilai : null;
}

/** Seperti `mudhariBerirab` untuk dua kata: لَن نُّؤْمِنَ. Kata yang membuatnya nashab atau jazm harus ikut terlihat. */
function amilBersama(nilai, kata, r) {
  const hasil = gabung(kata.map((k) => mudhariBerirab(nilai, k, r)));
  if (!hasil) return hasil;
  const { lokasi_amil: amil } = r.irabFiil.get(kata.find((k) => mudhariBerirab(nilai, k, r)).lokasi);
  return kata.some((k) => amil.startsWith(`${k.lokasi}:`)) ? true : null;
}

/**
 * Af'al khamsah: mudhari' dengan alif, wawu, atau ya' untuk pelakunya, dari yang lolos saringan. false untuk mudhari' lain,
 * termasuk yang bersambung nun para perempuan, dan untuk madhi serta amr, misalnya دَخَلُوا۟.
 */
function afalKhamsah(k, r) {
  const fiil = inti(r.potongan.get(k.lokasi)).filter((p) => p.jenis === 'fiil');
  if (!fiil.length) return false;
  if (fiil.length > 1) return null;
  const [{ bentuk }] = fiil;
  if (!bentuk.includes('waktu=mudhari')) return false;
  const i = r.irabFiil.get(k.lokasi);
  if (i) return i.khamsah === 'ya';
  if (/jins=pr;jumlah=banyak|orang=1|orang=3;jins=\w+;jumlah=satu|orang=2;jins=lk;jumlah=satu/.test(bentuk)) return false;
  return null;
}

/** إِنْ, مَنْ, مَا, dan kata lain yang berarti jika atau siapa saja yang. لَوْ juga termasuk, tetapi tidak menjazmkan. */
const kataSyarat = (k, r) => inti(r.potongan.get(k.lokasi)).some((p) => p.kelas === 'COND');
const disisihkanJazm = (k, r, alasan) => {
  const s = r.sisihFiil.get(k.lokasi);
  return s?.label === 'jazm' && s.alasan === alasan;
};

/**
 * Mudhari' yang jazm karena kata syarat: fi'il syarat tepat sesudah kata syaratnya, atau jawab pertama sesudahnya yang
 * tidak diawali huruf. null untuk yang hanya mungkin jawab, misalnya ma'thuf وَيُثَبِّتْ, dan untuk amr seperti di `fiil=jazm`.
 */
function fiilSyarat(k, r) {
  const potongan = r.potongan.get(k.lokasi);
  const fiil = inti(potongan).filter((p) => p.jenis === 'fiil');
  if (!fiil.length) return false;
  if (fiil.length > 1 || fiil[0].bentuk.includes('waktu=amr')) return null;
  if (!fiil[0].bentuk.includes('waktu=mudhari')) return false;
  if (disisihkanJazm(k, r, 'syarat')) return true;
  const [surah, ayat, nomor] = k.lokasi.split(':');
  const depan = Array.from({ length: nomor - 1 }, (_, i) => r.kata.get(`${surah}:${ayat}:${i + 1}`));
  const lolos = r.irabFiil.get(k.lokasi);
  // Di وَمَن لَّمْ يَحْكُم, yang menjazmkan لَمْ, tetapi fi'ilnya tetap syarat.
  if (lolos) return lolos.irab === 'jazm' && depan.some((x) => kataSyarat(x, r)) ? null : false;
  if (!disisihkanJazm(k, r, 'tanpa-amil') || menyambung(potongan)) return null;
  const syarat = depan.findLastIndex((x) => disisihkanJazm(x, r, 'syarat'));
  const antara = depan.slice(syarat + 1);
  // Di أَوْ تُخْفُوهُ, fi'ilnya ma'thuf.
  if (depan.length && r.potongan.get(depan.at(-1).lokasi).some((p) => p.peran === 'inti' && hurufBertugas('athaf', p))) return null;
  return syarat >= 0 && !antara.some((x) => x.jenis.includes('fiil') || kataSyarat(x, r)) ? true : null;
}

/** Kata syarat dan mudhari' jazm sesudahnya: فَمَن يَعْمَلْ. false untuk إِذَا dan لَوْ, dan untuk mudhari' yang jelas bukan syarat. */
function syaratBersama(a, b, r) {
  if (kataSyarat(a, r) && !potonganLema(a, r, 'لَو')) return disisihkanJazm(b, r, 'syarat') ? true : null;
  const ya = fiilSyarat(b, r);
  return ya === false ? false : null;
}

/**
 * Fi'il yang bersambung nun taukid. Sumber melewatkan beberapa, misalnya لَـَٔاتِيَنَّهُم, jadi mudhari' dan amr tanpa tanda
 * di sumber tetapi memuat nun bertasydid atau berakhiran tanwin bernilai null.
 */
function bertaukid(k, r) {
  const potongan = r.potongan.get(k.lokasi);
  const fiil = inti(potongan).filter((p) => p.jenis === 'fiil');
  if (!fiil.length) return false;
  if (potongan.some((p) => p.peran === 'akhiran' && p.kelas === 'EMPH')) return true;
  if (!/waktu=(mudhari|amr)/.test(fiil[0].bentuk)) return false;
  const akhir = k.teks.normalize('NFD').slice(1);
  return /ن[\u064B-\u0650]?\u0651/u.test(akhir) || /\u064B/u.test(akhir) ? null : false;
}

const fiilDikenai = new WeakMap();
/** Letak setiap fi'il yang maf'ul bihnya lolos saringan. */
function daftarDikenai(r) {
  if (!fiilDikenai.has(r)) fiilDikenai.set(r, new Set([...r.irab.values()].filter((i) => i.kedudukan === 'maful-bih').map((i) => i.pasangan)));
  return fiilDikenai.get(r);
}

/**
 * Muta'addi kalau yang dikenai disebut di ayat itu, berupa isim atau kata ganti yang menempel. Lazim, yaitu false, untuk
 * wazan ٱنفَعَلَ dan lema yang didaftar di `lazim` di syarat.json. null untuk fi'il lain, termasuk yang objeknya tidak disebut.
 */
function mutaaddi(k, r) {
  const fiil = inti(r.potongan.get(k.lokasi)).filter((p) => p.jenis === 'fiil');
  if (!fiil.length) return false;
  if (fiil.length > 1 || fiil[0].bentuk.includes('bina=majhul')) return null;
  if (/wazan=7(;|$)/.test(fiil[0].bentuk) || r.syarat.syarat['fiil=mutaaddi'].lazim.includes(fiil[0].lema)) return false;
  return daftarDikenai(r).has(fiil[0].lokasi) || berobjek(k, r) ? true : null;
}
const bertanwin = new WeakMap();
/** Isim yang bertanwin di salah satu ayat, jadi bukan ghairu munsharif. */
function daftarBertanwin(r) {
  if (!bertanwin.has(r)) {
    const isim = [...r.kata.values()].map((k) => isimTunggal(k, r)).filter((p) => p && TANWIN.test(p.teks));
    bertanwin.set(r, new Set(isim.map((p) => p.lema)));
  }
  return bertanwin.get(r);
}

/** Dua kata yang memuat kata di tempat jar, termasuk isim mabni sesudah huruf jar atau mudhaf: صِرَٰطَ ٱلَّذِينَ. */
function tempatSetelah(a, b, r) {
  const potongan = r.potongan.get(a.lokasi);
  // Sesudah fi'il, isim mabni menjadi pelaku atau yang dikenai.
  if (!isimMabni(r.potongan.get(b.lokasi)) || inti(potongan).every((p) => p.jenis === 'fiil')) {
    const [x, y] = [a, b].map((k) => tempatJar(k, r));
    return isimMabni(r.potongan.get(b.lokasi)) ? x : gabung([x, y]);
  }
  if (r.potongan.get(b.lokasi).some((p) => p.peran === 'awalan' && p.jenis === 'huruf' && p.kelas !== 'DET')) return null;
  if (potongan.length === 1 && hurufBertugas('jar', potongan[0])) return true;
  const p = isimTunggal(a, r);
  // Isim yang bisa bertanwin, tetapi di sini tanpa ال dan tanpa tanwin, pasti mudhaf. Yang dipanggil dan yang
  // setelah لَا juga tanpa tanwin, jadi tidak dipakai.
  const mudhaf = p?.irab && p.kelas === 'N' && !beral(a, r) && !p.akhiran.length && !TANWIN.test(p.teks) && daftarBertanwin(r).has(p.lema);
  return mudhaf && !potongan.some(panggilan) && !(sebelum(a, r) && potonganLema(sebelum(a, r), r, 'لَا')) ? true : null;
}

const pelaku = (p) => ['orang', 'jins', 'jumlah'].map((x) => new RegExp(`${x}=(\\w+)`).exec(p.bentuk)?.[1]).join();

/** Letak akhiran yang menjadi pelaku fi'ilnya, misalnya نَا di خَلَقْنَا. -1 kalau tidak ada. */
function letakPelaku(fiil, akhiran) {
  const siapa = pelaku(fiil);
  // "Dia" tidak punya akhiran pelaku, jadi kata ganti di belakangnya pasti yang dikenai.
  return /^3,\w+,satu$/.test(siapa) ? -1 : akhiran.findIndex((p) => pelaku(p) === siapa);
}

const akhiranDhamir = (potongan) => potongan.filter((p) => p.peran === 'akhiran' && p.kelas === 'PRON');

/**
 * Fi'il yang ditempeli kata ganti yang dikenai perbuatan: خَلَقَكُمْ, أَعْطَيْنَٰكَ. Kata ganti pertama yang cocok
 * dengan pelakunya adalah pelaku. null kalau kata gantinya ada tetapi tidak ditulis, misalnya يَهْدِينِ.
 */
function berobjek(k, r) {
  const potongan = r.potongan.get(k.lokasi);
  const fiil = inti(potongan).filter((p) => p.jenis === 'fiil');
  if (fiil.length !== 1) return false;
  const akhiran = akhiranDhamir(potongan);
  const letak = letakPelaku(fiil[0], akhiran);
  const objek = akhiran.filter((_, i) => i !== letak);
  if (!objek.length) return false;
  return objek.some((p) => p.teks && p.teks !== 'نِ') ? true : null;
}

const hurufJarMenempel = (p) => p.peran === 'awalan' && p.kelas === 'P';

/**
 * Tempelan satu kata: huruf di depan dan kata ganti di belakang. ال tidak dihitung, karena bagian dari isimnya.
 * Di لَكَ, kata gantinya menempel di belakang لَ. null kalau ada akhiran pelaku seperti di خَلَقْنَا, yang sudah
 * diajarkan sebagai bentuk fi'ilnya, atau kata gantinya tidak ditulis seperti di رَبِّ.
 */
export function tempelan(potongan) {
  const pokok = inti(potongan);
  const akhiran = potongan.filter((p) => p.peran === 'akhiran');
  if (pokok.length !== 1 || akhiran.some((p) => p.kelas !== 'PRON' || !p.teks || p.teks === 'نِ')) return null;
  if (pokok[0].jenis === 'fiil' && letakPelaku(pokok[0], akhiran) >= 0) return null;
  const gantiSaja = pokok[0].kelas === 'PRON' && potongan.some(hurufJarMenempel);
  return {
    depan: potongan.filter((p) => p.peran === 'awalan' && p.jenis === 'huruf' && p.kelas !== 'DET'),
    belakang: gantiSaja ? pokok : akhiran,
    kata: potongan.filter((p) => p.kelas !== 'DET').length,
  };
}

const TEMPELAN = {
  // Berapa kata di dalam satu tulisan. Yang ber-ال bisa dihitung dua cara, jadi tidak dipakai di soal.
  'belah=tiga': (t, p) => (p.some((x) => x.kelas === 'DET') ? null : t.kata === 3),
  'tempel=depan': (t) => t.depan.length > 0,
  'tempel=belakang': (t) => t.belakang.length > 0,
  // Kata ganti yang menempel di huruf: لَكَ, فِيهِ.
  'dhamir=huruf': (t, p) => t.belakang.length > 0 && (inti(p)[0].jenis === 'huruf' || inti(p)[0].kelas === 'PRON'),
};

// Tugas huruf, dilihat dari kelas potongannya. `ragu` untuk kelas yang golongannya diperselisihkan atau baru
// diajarkan nanti, misalnya فَـ yang memulai kalimat baru, atau لِـ di depan fi'il. Kata yang memuatnya tidak dipakai.
const HURUF = {
  jar: { ya: ['P'], ragu: ['PRP', 'SUB'] },
  athaf: { ya: ['CONJ'], ragu: ['REM', 'RSLT', 'SUP', 'CIRC', 'CAUS', 'COM'] },
  istifham: { ya: ['INTG'], ragu: ['EQ'] },
  nafi: { ya: ['NEG'], ragu: ['PRO'] },
};
// وَ dan تَـ untuk sumpah sekelas dengan huruf jar di sumber, tetapi artinya “demi” dan baru dikenalkan di 4.3.
const sumpah = (p) => p.kelas === 'P' && p.peran === 'awalan' && /^[وت]/u.test(p.teks);

/**
 * Nomor wazan fi'il di sumber, '1' untuk mujarrad. Sumber tidak menulis nomornya untuk mujarrad, tetapi kadang juga
 * lupa menulisnya untuk mazid, misalnya فَتَمَارَوْا۟ di 54:36:4. Jadi kata tanpa nomor baru dianggap mujarrad kalau
 * lemanya cuma tiga huruf. Akar empat huruf bukan keduanya, hasilnya null.
 */
function nomorWazan(k, r) {
  const nomor = /wazan=(\d+)/.exec(k.bentuk)?.[1];
  const akar = k.akar.split(' ').length;
  if (nomor) return akar === 3 ? nomor : null;
  const [{ lema }] = inti(r.potongan.get(k.lokasi));
  return akar === 3 && kerangka(lema).length <= 3 ? '1' : null;
}

/** Fi'il yang wazannya satu dari `dicari`. Selain fi'il pasti bukan. */
function berwazan(k, r, cocok) {
  if (k.jenis !== 'fiil') return k.jenis.includes('fiil') ? null : false;
  const nomor = nomorWazan(k, r);
  return nomor === null ? null : cocok(nomor);
}

/**
 * Golongan fi'il menurut huruf akarnya, misalnya `mitsal` untuk akar yang diawali و atau ي. Satu fi'il bisa dua golongan:
 * جَآءَ ajwaf sekaligus mahmuz. Lafif punya dua huruf 'illat, dan kitab berbeda-beda menyebutnya mitsal atau naqish juga,
 * jadi hasilnya null kalau yang ditanya salah satunya. Akar empat huruf dan لَيْسَ, yang tidak punya mudhari', juga null.
 */
const ILLAT = /[وي]/;
const GOLONGAN = {
  mitsal: ([a]) => ILLAT.test(a),
  ajwaf: ([, b]) => ILLAT.test(b),
  naqish: ([, , c]) => ILLAT.test(c),
  mahmuz: (akar) => akar.includes('ء'),
  mudhaaf: ([, b, c]) => b === c,
};
function bergolongan(nama, k, r) {
  if (k.jenis !== 'fiil') return k.jenis.includes('fiil') ? null : false;
  const akar = k.akar.split(' ');
  if (akar.length !== 3 || k.akar === 'ل ي س' || inti(r.potongan.get(k.lokasi)).length > 1) return null;
  const lafif = akar.filter((h) => ILLAT.test(h)).length > 1;
  if (nama === 'lafif') return lafif;
  const cocok = GOLONGAN[nama](akar);
  return lafif && cocok && nama !== 'mahmuz' ? null : cocok;
}

// Kata khusus di 10.13, menurut lemanya.
const FIIL_KHUSUS = { hampir: /^(يَكاد|يَكَاد|كاد|كَاد|عَسَى)/u, pujian: /^(نِعْم|بِئْس)/u };
function fiilKhusus(nama, k, r) {
  const fiil = inti(r.potongan.get(k.lokasi)).filter((p) => p.jenis === 'fiil');
  return fiil.length > 1 ? null : fiil.length === 1 && FIIL_KHUSUS[nama].test(fiil[0].lema);
}

/** Mudhaf ilaih yang lolos saringan. null untuk kata mabni, kata berdhamir, dan yang berlabel Poss tetapi disisihkan. */
function isimMudhafIlaih(k, r) {
  const potongan = r.potongan.get(k.lokasi);
  const isim = inti(potongan).filter((p) => p.jenis === 'isim');
  if (!isim.length) return false;
  if (akhiranDhamir(potongan).length || isim.some((p) => MABNI.includes(p.kelas))) return null;
  // Keterangan waktu yang tidak jar, misalnya إِذَا, jelas bukan mudhaf ilaih.
  if (isim.some((p) => !MURAB.includes(p.kelas))) return isim.some((p) => p.bentuk.includes('irab=jar')) ? null : false;
  // Sumber mencatat مَعَ sebagai huruf jar, sedangkan kitab menyebutnya zharaf yang menjadi mudhaf.
  const a = sebelum(k, r);
  if (a && inti(r.potongan.get(a.lokasi)).some((p) => /^مَع\d?$/u.test(p.lema))) return null;
  const i = r.irab.get(k.lokasi);
  if (i) return i.kedudukan === 'mudhaf-ilaih';
  return berlabel(k, r, 'Poss') || !r.label.has(k.lokasi) ? null : false;
}

// Huruf yang menempel di depan isim, untuk 10.12: wawu sumpah, dan lam yang menguatkan.
const DEPAN = { sumpah: (p) => sumpah(p), penguat: (p) => p.kelas === 'EMPH' && p.peran === 'awalan' };

/** Apakah satu potongan kata adalah huruf dengan tugas itu, misalnya `jar`. */
export function hurufBertugas(tugas, p) {
  if (p.jenis !== 'huruf') return false;
  if (Object.hasOwn(DEPAN, tugas)) return DEPAN[tugas](p);
  if (sumpah(p)) return tugas === 'jar' ? null : false;
  return HURUF[tugas].ya.includes(p.kelas) ? true : HURUF[tugas].ragu.includes(p.kelas) ? null : false;
}

const gabung = (hasil) => (hasil.includes(true) ? true : hasil.includes(null) ? null : false);
export const bolehFrasa = (syarat) => Object.hasOwn(FRASA, syarat);

/** Seperti `penuhi`, untuk pilihan yang berisi satu atau dua kata. */
export const penuhiPilihan = (syarat, kata, r) => (kata.length === 1 ? penuhi(syarat, kata[0], r) : FRASA[syarat](kata, r));

/**
 * Syarat tentang huruf akar: akar tertentu yang ditulis di `akar` di syarat.json, atau `akar=illat` untuk akar yang
 * memuat و atau ي. null kalau sumbernya tidak menyebut akarnya, atau satu tulisan berisi dua kata inti.
 */
function berakar(syarat, k, r) {
  if (k.akar.includes('?') || k.akar.includes('+')) return null;
  return syarat === 'akar=illat' ? /[وي]/.test(k.akar) : k.akar === r.syarat.syarat[syarat].akar;
}

const TANDA_ASLI = ['dhammah', 'fathah', 'kasrah', 'sukun'];
const HARAKAT_ASLI = { fathah: '\u064E', kasrah: '\u0650' };

/** Tulisan tanpa tatweel, alif yang tidak dibaca, dan tanda mad, supaya akhirannya mudah dicocokkan. */
const polos = (s) => s.normalize('NFC').replace(/آ/g, 'ا').replace(/[\u0640\u0653\u06DF]/gu, '').replace(/ى/g, 'ي');
const pokokKata = (s) => kerangka(polos(s)).replace(/ا/g, '').replace(/[ةه]$/, '');

/** Isim mu'rab satu-satunya di tulisan itu, beserta label i'rab, jumlah, dan akhiran sesudahnya. null kalau tidak ada. */
function isimTunggal(k, r) {
  const potongan = r.potongan.get(k.lokasi);
  const [p, ...lain] = inti(potongan);
  if (lain.length || p?.jenis !== 'isim' || !MURAB.includes(p.kelas)) return null;
  const bentuk = (nama) => new RegExp(`${nama}=(\\w+)`).exec(p.bentuk)?.[1];
  return { ...p, irab: bentuk('irab'), jumlah: bentuk('jumlah'), jins: bentuk('jins'), akhiran: akhiranDhamir(potongan) };
}

/**
 * Asma' khamsah yang memakai huruf: أَب, أَخ, dan ذُو untuk satu, digabung dengan kata lain selain “-ku”. Mengembalikan
 * huruf tandanya. null kalau bukan. Mulut, فَاهُ, tidak dikenali, jadi tidak dipakai di soal.
 */
function hurufKhamsah(p, k, r) {
  if (p.jumlah !== 'satu' || p.jins !== 'lk' || !/^(أَبٌ|أَخ|ذُو)$/u.test(p.lema)) return null;
  const m = /^(?:أَ[بخ]|ذ)(?:\u064F(و)|\u064E(ا)|\u0650(ي))$/u.exec(polos(p.teks));
  if (!m) return null;
  if (p.akhiran.length) return /orang=1;jumlah=satu/.test(p.akhiran[0].bentuk) ? null : (m[1] ?? m[2] ?? m[3]);
  // Tanpa kata ganti, kata sesudahnya harus mudhaf ilaih, misalnya أَبِى لَهَبٍ.
  const [surah, ayat, nomor] = k.lokasi.split(':');
  const sesudah = r.kata.get(`${surah}:${ayat}:${Number(nomor) + 1}`);
  return sesudah && /irab=jar/.test(inti(r.potongan.get(sesudah.lokasi))[0].bentuk) ? (m[1] ?? m[2] ?? m[3]) : null;
}

/** Huruf yang menjadi tanda mutsanna atau jamak mudzakkar salim. null kalau bukan, misalnya شَيَـٰطِينَ dan كِلَا. */
function hurufSalim(p) {
  const teks = polos(p.teks);
  if (p.jumlah === 'dua') return /^كِل/u.test(teks) ? null : (/(ا)(?:نِ)?$/u.exec(teks) ?? /\u0670()نِ$/u.exec(teks) ?? /(ي)[\u0652\u0650]?(?:نِ)?$/u.exec(teks))?.[1]?.replace(/^$/, 'ا') ?? null;
  // مَسَـٰكِين jamak taksir, tetapi sumber mencatatnya seperti jamak salim.
  if (p.jumlah !== 'banyak' || p.jins !== 'lk' || teks.startsWith('مَسَٰك')) return null;
  const m = /^(.+?)(?:\u064F\u0651?(و)|\u0650\u0651?(ي))(?:نَ|ا)?$/u.exec(teks);
  // Pokok katanya sama dengan bentuk satunya. ٱلْعَـٰلَمِينَ dan أُو۟لُوا۟ dicatat sumber dengan akhirannya.
  return m && pokokKata(m[1]) === pokokKata(polos(p.lema).replace(/(\u0650\u0651?ين?|\u064F\u0651?ونَ?)$/u, '')) ? (m[2] ?? m[3]) : null;
}

const IRAB_HURUF = {
  // Alif di mutsanna untuk rafa', sedangkan di asma' khamsah untuk nashab.
  salim: { ا: ['rafa'], و: ['rafa'], ي: ['nashab', 'jar'] },
  khamsah: { ا: ['nashab'], و: ['rafa'], ي: ['jar'] },
};

/** Isim yang tandanya huruf: { boleh: i'rab menurut hurufnya, irab: label sumber kalau cocok }. null kalau bukan. */
function bertandaHuruf(k, r) {
  const p = isimTunggal(k, r);
  if (!p) return null;
  const khamsah = hurufKhamsah(p, k, r);
  const huruf = khamsah ?? hurufSalim(p);
  if (!huruf) return null;
  const boleh = IRAB_HURUF[khamsah ? 'khamsah' : 'salim'][huruf];
  return { khamsah: khamsah !== null, boleh, irab: boleh.includes(p.irab) ? p.irab : null };
}

/** Jamak muannats salim: akhiran -at-nya tambahan, jadi أَصْوَٰت dan أَمْوَٰت bukan. */
function muannatsSalim(k, r) {
  const p = isimTunggal(k, r);
  if (!p) return r.potongan.get(k.lokasi).some((x) => x.peran === 'inti' && x.jenis === 'isim' && MURAB.includes(x.kelas)) ? null : false;
  const m = /^(.+)[\u0670ا]ت([\u064B-\u0650])$/u.exec(polos(p.teks));
  if (!m || p.jins !== 'pr' || p.jumlah !== 'banyak') return m && p.jumlah !== 'satu' && p.jumlah !== 'dua' ? null : false;
  return pokokKata(m[1]) === pokokKata(polos(p.lema).replace(/[\u0670ا]ت$/u, '')) || polos(p.lema) === polos('سَمَآء') ? true : null;
}

/** Jamak muannats salim yang nashab, misalnya وَعَمِلُوا۟ ٱلصَّـٰلِحَـٰتِ. Selain itu false kalau i'rabnya jelas. */
function nashabKasrah(k, r) {
  const i = r.irab.get(k.lokasi);
  if (i) return false;
  const p = isimTunggal(k, r);
  return muannatsSalim(k, r) && p.irab === 'nashab' && /[\u0650\u064D]$/u.test(p.teks) ? true : null;
}

/**
 * I'rab satu kata, misalnya `irab=rafa`: isim dan mudhari' yang lolos saringan dan bertanda asli, isim yang tandanya
 * huruf, dan jamak muannats salim yang nashab. null untuk kata lain, termasuk yang mabni.
 */
function berirab(nilai, k, r) {
  const i = r.irab.get(k.lokasi) ?? r.irabFiil.get(k.lokasi);
  if (i) return TANDA_ASLI.includes(i.tanda) ? i.irab === nilai : null;
  const h = bertandaHuruf(k, r);
  if (h) return !h.boleh.includes(nilai) ? false : h.boleh.length === 1 || h.irab ? h.irab === nilai || (h.irab === null ? null : false) : null;
  return nashabKasrah(k, r) ? nilai === 'nashab' : null;
}

/** Isim yang tandanya huruf. Kata ganti dan isim mabni tidak bertanda. null kalau tandanya tidak jelas. */
function tandaHuruf(k, r) {
  const h = bertandaHuruf(k, r);
  if (h) return h.irab ? true : null;
  const isim = inti(r.potongan.get(k.lokasi)).filter((p) => p.jenis === 'isim');
  // هَـٰذَانِ dan ٱلَّذَيْنِ diperselisihkan, jadi tidak dipakai.
  if (!isim.some((p) => MURAB.includes(p.kelas))) return isim.some((p) => p.kelas !== 'PRON' && /jumlah=dua/.test(p.bentuk)) ? null : false;
  if (r.irab.has(k.lokasi) || muannatsSalim(k, r)) return false;
  // Harakat di akhirnya jelas, kecuali sesudah nun, wawu, dan ya', yang bisa jadi bagian dari tanda huruf.
  return isim.length === 1 && !/jumlah=dua/.test(isim[0].bentuk) && /[^نويى][\u0651]?[\u064B-\u0650][\u0651]?ا?$/u.test(polos(isim[0].teks)) ? false : null;
}

/** Asma' khamsah yang memakai huruf. null untuk أَب, أَخ, dan ذُو yang bentuknya lain, kecuali untuk dua dan banyak. */
function asmaKhamsah(k, r) {
  const p = isimTunggal(k, r);
  if (bertandaHuruf(k, r)?.khamsah) return bertandaHuruf(k, r).irab ? true : null;
  return p?.jumlah === 'satu' && p.jins === 'lk' && /^(أَب|أَخ|ذُو|فُوه)/u.test(p.lema) && /^(ء ب و|ء خ و|\?|ف و ه)$/.test(p.akar) ? null : false;
}

const panggilan = (x) => x.kelas === 'VOC';

/** Selain jamak salim, angka belas dan أَشَدَّ di 2:200 tidak pasti jar. مِصْر, ثَمُود, dan سِينِين kadang munsharif atau diperselisihkan. */
const RAGU_MUNSHARIF = /^(عَشْرَة|أَشَدّ|مِصْر|ثَمُود|سِينِين)$/u;
// Pola yang umumnya ghairu munsharif: أَفْعَل, مَفَاعِل, فَعْلَاء, dan yang berakhir alif.
const POLA_MUNSHARIF = [/^[أا]\u064E\P{M}\u0652\P{M}\u064E/u, /^\P{M}\u064E\P{M}\u064E(\u0670|ا)\P{M}\u0650/u, /اء\p{M}*$/u, /(^|[^\u064B])[اي]\u0670?$/u];

/** Jar yang akhirnya fathah tanpa tanwin, misalnya إِلَىٰ فِرْعَوْنَ. Hanya isim ghairu munsharif yang begitu. */
function jarFathah(p) {
  return p.irab === 'jar' && !p.akhiran.length && /\u064E$/u.test(p.teks) && !/(\u0650[يى]|\u064Fو)نَ$/u.test(p.teks) && p.jumlah !== 'dua' && !RAGU_MUNSHARIF.test(p.lema);
}

const namaMunsharif = new WeakMap();
/** Nama yang di salah satu ayat jar dengan fathah, misalnya إِبْرَاهِيم dan مَرْيَم. */
function daftarNama(r) {
  if (!namaMunsharif.has(r)) {
    const nama = new Set();
    for (const k of r.kata.values()) {
      const p = isimTunggal(k, r);
      if (p?.kelas === 'PN' && jarFathah(p)) nama.add(p.lema);
    }
    namaMunsharif.set(r, nama);
  }
  return namaMunsharif.get(r);
}

/**
 * Isim ghairu munsharif: yang jar dengan fathah di ayat itu, atau nama yang terbukti begitu di ayat lain. null untuk
 * yang polanya mirip tetapi tidak terbukti di ayatnya, juga yang ber-ال atau mudhaf, misalnya فِى ٱلْمَسَـٰجِدِ.
 */
function ghairuMunsharif(k, r) {
  const potongan = r.potongan.get(k.lokasi);
  const p = isimTunggal(k, r);
  if (!p) return inti(potongan).some((x) => x.jenis === 'isim' && MURAB.includes(x.kelas)) ? null : false;
  // Yang dipanggil, misalnya يَـٰمَرْيَمُ, mabni.
  if (!p.irab || potongan.some(panggilan) || p.teks.includes(' ')) return null;
  const al = potongan.some((x) => x.kelas === 'DET');
  const nama = daftarNama(r).has(p.lema);
  const tanwin = /[\u064B-\u064D]/u.test(p.teks);
  if (!al && !tanwin && (jarFathah(p) || (nama && !p.akhiran.length))) return true;
  if (nama || RAGU_MUNSHARIF.test(p.lema) || POLA_MUNSHARIF.some((x) => x.test(polos(p.teks)))) return null;
  if (al || tanwin || p.akhiran.length) return false;
  return p.irab === 'jar' && /\u0650$/u.test(p.teks) ? false : null;
}

/** Apakah isim mu'rab itu tandanya tersembunyi: berakhir alif, digabung dengan “-ku”, atau berakhir ya' asli. */
function isimTersembunyi(k, r) {
  const p = isimTunggal(k, r);
  if (!p) return inti(r.potongan.get(k.lokasi)).some((x) => x.jenis === 'isim' && MURAB.includes(x.kelas)) || isimMabni(r.potongan.get(k.lokasi)) === null ? null : false;
  if (!p.irab || r.potongan.get(k.lokasi).some(panggilan)) return null;
  if (r.irab.has(k.lokasi) || bertandaHuruf(k, r)) return false;
  const teks = p.teks.normalize('NFC').replace(/[\u0640\u0653]/gu, '');
  const salim = p.jumlah === 'dua' || (p.jumlah === 'banyak' && p.jins === 'lk' && /[يىو]$/u.test(teks));
  if (salim) return null;
  if (p.akhiran.some((x) => /orang=1;jumlah=satu/.test(x.bentuk))) return p.akhiran[0].teks && /\u0650\u0651?$/u.test(teks) ? true : null;
  // Alif biasa bisa juga teman tanwin atau tanda asma' khamsah, jadi akarnya harus berakhir wawu atau ya'.
  if (/\u064E(ى|ى\u0670)$|\u064Bى$/u.test(teks) || (/\u064Eا$/u.test(teks) && /[وي]$/.test(p.akar))) return asmaKhamsah(k, r) === false ? true : null;
  // ٱلْهَادِى: dhammah dan kasrahnya tersembunyi, sedangkan fathahnya tampak.
  if (/\u0650[ىي]$/u.test(teks)) return p.irab !== 'nashab' && /[وي]$/.test(p.akar) ? true : null;
  // ٱلدَّاعِ: ya'-nya tidak ditulis, jadi kasrahnya bukan tanda.
  if (/[وي]$/.test(p.akar) && /[^ويىء][\u064D\u0650]\u0651?$/u.test(teks)) return null;
  return /[\u064B-\u0650]\u0651?ا?$/u.test(teks) ? false : null;
}

/** I'rab taqdiri, di isim dan di mudhari' yang berakhir alif, wawu, atau ya', misalnya يَخْشَىٰ. Kata mabni tidak termasuk. */
function taqdiri(k, r) {
  const pokok = inti(r.potongan.get(k.lokasi));
  if (pokok.length > 1) return null;
  if (pokok[0]?.jenis !== 'fiil') return isimTersembunyi(k, r);
  const i = r.irabFiil.get(k.lokasi);
  return i ? i.tanda === 'taqdir' : pokok[0].bentuk.includes('waktu=mudhari') ? null : false;
}

/**
 * Harakat akhir isim yang lolos saringan, misalnya `akhir=kasrah`. Selain isim tidak memenuhinya. null kalau isimnya
 * tidak lolos, atau diikuti kata ganti seperti رَبِّكَ, karena akhir isimnya bukan akhir tulisannya.
 */
function berakhir(tanda, k, r) {
  const potongan = r.potongan.get(k.lokasi);
  if (!inti(potongan).some((p) => p.jenis === 'isim')) {
    // Kata ganti di belakang fi'il atau huruf juga isim, jadi عَلَيْهِ tidak dipakai kalau yang dicari kasrah.
    return potongan.some((p) => p.jenis === 'isim') && k.teks.endsWith(HARAKAT_ASLI[tanda]) ? null : false;
  }
  const i = r.irab.get(k.lokasi);
  return i && potongan.at(-1).lokasi === i.lokasi ? i.tanda === tanda : null;
}

/**
 * Isim yang jar karena huruf jar. null untuk isim lain yang juga jar (mudhaf ilaih, sifat, atau yang mengikuti majrur),
 * yang i'rabnya tidak jelas, dan yang mabni tepat setelah huruf jar atau memuatnya.
 */
function isimMajrur(k, r) {
  const potongan = r.potongan.get(k.lokasi);
  const i = r.irab.get(k.lokasi);
  if (i) return i.kedudukan === 'majrur' ? true : i.irab === 'jar' ? null : false;
  if (potongan.some(hurufJarMenempel)) return null;
  if (!potongan.some((p) => p.jenis === 'isim' && p.peran === 'inti')) {
    // Kata ganti di belakang huruf jar, misalnya عَلَيْهِمْ, adalah majrurnya, tetapi i'rabnya tidak terlihat.
    return potongan.some((p) => p.jenis === 'isim') && potongan.some((p) => hurufBertugas('jar', p) !== false) ? null : false;
  }
  const irab = /irab=(\w+)/.exec(inti(potongan)[0].bentuk)?.[1];
  if (irab) return irab === 'jar' ? null : false;
  const [surah, ayat, nomor] = k.lokasi.split(':');
  const sebelum = r.potongan.get(`${surah}:${ayat}:${nomor - 1}`) ?? [];
  return isimMabni(potongan) && !sebelum.some((p) => hurufBertugas('jar', p) !== false) ? false : null;
}

/**
 * Ma'lum atau majhul, menurut label sumber yang cocok dengan harakatnya. Sumber keliru di beberapa kata: مِتُّمْ
 * berlabel majhul, sedangkan يُعْرَضُ tidak. Yang tidak cocok dijawab null, begitu juga yang tulisannya tidak
 * membedakan keduanya, misalnya يُلْقُونَ.
 */
function berbina(nilai, k, r) {
  const fiil = inti(r.potongan.get(k.lokasi)).filter((p) => p.jenis === 'fiil');
  if (!fiil.length) return false;
  const [{ teks, bentuk, akar }] = fiil;
  const waktu = /waktu=(\w+)/.exec(bentuk)?.[1];
  const majhul = bentuk.includes('bina=majhul');
  if (fiil.length > 1 || (waktu === 'amr' && majhul)) return null;
  if (waktu === 'amr') return nilai === 'majhul' ? false : null;
  const [awal, ...sisa] = teks.match(/[\u064E-\u0650]/gu) ?? [];
  const dhammah = awal === '\u064F';
  let cocok;
  if (waktu === 'madhi') {
    // قِيلَ dan سِيقَ berawal kasrah. Dengan pelaku lain, misalnya كِيدُوا۟, tulisannya juga bisa berarti amr.
    const sepertiQila = /^\P{M}\u0650\p{M}*ي/u.test(teks) && /orang=3;jins=\w+;jumlah=satu/.test(bentuk);
    cocok = majhul ? dhammah || sepertiQila : !(dhammah && sisa[0] === '\u0650');
  } else if (majhul) cocok = dhammah && !sisa.slice(0, -1).includes('\u0650');
  else {
    // Mudhari' ma'lum hanya berawal dhammah kalau madhinya empat huruf, dan huruf sebelum akhirnya kasrah.
    const empat = /wazan=[234](;|$)/.test(bentuk) || akar.split(' ').length === 4;
    cocok = !dhammah || (empat && sisa.includes('\u0650'));
  }
  return cocok ? majhul === (nilai === 'majhul') : null;
}

/**
 * Apakah satu kata memenuhi syarat soal? true, false, atau null kalau datanya
 * tidak cukup jelas. Kata yang null tidak boleh dipakai di soal itu.
 */
export function penuhi(syarat, k, r) {
  // Syarat gabungan, misalnya "mudhari=kami".
  const gabungan = r.syarat.syarat[syarat]?.bentuk;
  if (gabungan) {
    const hasil = gabungan.split(';').map((s) => penuhi(s, k, r));
    return hasil.includes(false) ? false : hasil.includes(null) ? null : true;
  }
  if (syarat.startsWith('akar=')) return berakar(syarat, k, r);
  // Kata yang tidak lolos saringan i'rab tidak boleh ditanyakan kedudukannya.
  if (syarat.startsWith('kedudukan=')) {
    const irab = r.irab.get(k.lokasi);
    return irab ? irab.kedudukan === r.syarat.syarat[syarat].kedudukan : null;
  }
  if (syarat.startsWith('irab=')) return berirab(syarat.slice(5), k, r);
  if (syarat.startsWith('akhir=')) return berakhir(syarat.slice(6), k, r);
  if (syarat === 'isim=majrur') return isimMajrur(k, r);
  // Susunan selalu dua kata, lihat FRASA.
  if (syarat.startsWith('susunan=')) return null;
  if (syarat === 'isim=mubtada') return isimMubtada(k, r);
  if (syarat.startsWith('isim=') && DARI_FIIL.includes(syarat.slice(5))) return isimBerkedudukan(syarat.slice(5), k, r);
  if (syarat.startsWith('isim=') && Object.hasOwn(PELENGKAP, syarat.slice(5))) return berpelengkap(syarat.slice(5), k, r);
  if (syarat === 'isim=adad') return bilangan(k, r);
  if (syarat === 'isim=mudhaf-ilaih') return isimMudhafIlaih(k, r);
  // Isim yang didahului wawu sumpah atau lam penguat, untuk latihan buru.
  const depan = /^isim=(sumpah|penguat)$/.exec(syarat)?.[1];
  if (depan) return inti(r.potongan.get(k.lokasi)).every((p) => p.jenis === 'isim') && r.potongan.get(k.lokasi).some(DEPAN[depan]);
  const khusus = /^fiil=(hampir|pujian)$/.exec(syarat)?.[1];
  if (khusus) return fiilKhusus(khusus, k, r);
  if (syarat === 'isim=isim-inna') return isimInna(k, r);
  if (syarat === 'isim=maful-kedua') return mafulKedua(k, r);
  if (syarat === 'isim=mathuf') return isimMathuf(k, r);
  if (syarat === 'fiil=mutaaddi') return mutaaddi(k, r);
  if (syarat === 'fiil=nashab' || syarat === 'fiil=jazm') return mudhariBerirab(syarat.slice(5), k, r);
  if (syarat === 'fiil=khamsah') return afalKhamsah(k, r);
  if (syarat === 'fiil=syarat') return fiilSyarat(k, r);
  if (syarat === 'fiil=taukid') return bertaukid(k, r);
  if (syarat === 'isim=naat') return isimNaat(k, r);
  if (syarat === 'tempat=jar') return tempatJar(k, r);
  if (syarat === 'nashab=kasrah') return nashabKasrah(k, r);
  if (syarat === 'tanda=huruf') return tandaHuruf(k, r);
  if (syarat === 'isim=muannats-salim') return muannatsSalim(k, r);
  if (syarat === 'isim=khamsah') return asmaKhamsah(k, r);
  if (syarat === 'isim=ghairu-munsharif') return ghairuMunsharif(k, r);
  if (syarat === 'isim=taqdiri') return inti(r.potongan.get(k.lokasi)).some((p) => p.jenis === 'isim') ? isimTersembunyi(k, r) : false;
  if (syarat === 'tanda=taqdiri') return taqdiri(k, r);
  if (syarat === 'isim=mabni') return isimMabni(r.potongan.get(k.lokasi));
  if (syarat.startsWith('bina=')) return berbina(syarat.slice(5), k, r);
  const { kelas } = r;
  if (syarat === 'fiil=tanda') return bertandaFiil(k, r);
  if (syarat === 'fiil=objek') return berobjek(k, r);
  if (Object.hasOwn(TEMPELAN, syarat)) {
    const potongan = r.potongan.get(k.lokasi);
    const t = tempelan(potongan);
    return t && TEMPELAN[syarat](t, potongan);
  }
  const golongan = /^fiil=(mitsal|ajwaf|naqish|lafif|mahmuz|mudhaaf)$/.exec(syarat)?.[1];
  if (golongan) return bergolongan(golongan, k, r);
  if (syarat === 'fiil=mazid') return berwazan(k, r, (n) => n !== '1');
  const wazan = /^fiil=wazan(\d+)$/.exec(syarat)?.[1];
  if (wazan) return berwazan(k, r, (n) => n === wazan);
  if (syarat === 'al') {
    if (kelas.get(k.lokasi).includes('DET')) return true;
    // ٱللَّه, ٱلَّذِينَ, dan sejenisnya: tampak berawalan ال, tetapi sumber tidak menandainya.
    return k.jenis !== 'fiil' && /\u0671ل|لل/u.test(k.teks.replace(/[\u064E-\u0652]/g, '')) ? null : false;
  }
  if (syarat === 'tanwin') return /[\u064B-\u064D]/.test(k.teks);
  const [kunci, nilai] = syarat.split('=');
  const jenis = k.jenis.split('+');
  if (kunci === 'jenis') {
    const sama = jenis.filter((j) => j === nilai).length;
    return sama === 0 ? false : sama === jenis.length ? true : null;
  }
  if (kunci === 'huruf') return gabung(r.potongan.get(k.lokasi).map((p) => hurufBertugas(nilai, p)));
  if (kunci === 'isim' && ISIM[nilai]) return ISIM[nilai](r.potongan.get(k.lokasi));
  if (jenis.length > 1) return null;
  const bentuk = new Map(k.bentuk.split(';').map((b) => b.split('=')));
  if (bentuk.has(kunci)) return bentuk.get(kunci) === nilai;
  // Isim untuk dua selalu disebut di sumber. Yang tidak disebut dan berakhiran -an, misalnya شَيْطَٰن, untuk satu.
  if (kunci === 'jumlah' && nilai === 'dua' && k.jenis === 'isim') return false;
  // Sumber selalu menyebut waktu fi'il, jadi kata tanpa waktu memang bukan fi'il.
  // Keterangan lain yang kosong berarti tidak disebut, bukan berarti tidak ada.
  return kunci === 'waktu' ? false : null;
}
