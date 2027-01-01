// Membaca semua data yang dirujuk berkas pelajaran, dan menjawab pertanyaan tentangnya.
import { readdirSync, readFileSync } from 'node:fs';
import { bacaTabel } from '../kata/periksa.mjs';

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
  return {
    kata: petaKata,
    kelas,
    potongan: potonganKata,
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
    ]),
    arti: bacaJson('data/arti/arti-ayat.json').ayat,
    bentuk: bacaJson('data/materi/bentuk.json'),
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
};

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
  const { kelas } = r;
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
