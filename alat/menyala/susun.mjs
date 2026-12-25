// Menyusun data/materi/menyala.json: kapan setiap kata di surah Beranda menyala.
// Aturannya dijelaskan di docs/beranda.md.
import { readFileSync, writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { bacaTabel } from '../kata/periksa.mjs';
import { bacaRujukan, kataDi, penuhi } from '../pelajaran/rujukan.mjs';

export const FORMAT = 1;
export const BERKAS = new URL('../../data/materi/menyala.json', import.meta.url);

/** Surah yang tampil di Beranda, berurutan. Surah berikutnya muncul setelah semua kata sebelumnya menyala. */
const SURAH = [1];

/** “Memilah setiap kata”. Setelah pelajaran ini tidak ada lagi kata yang belum bisa dikenali. */
const PELAJARAN_PILAH = '4.11';

// “Isim” sendiri bukan tanda: isim baru dikenali dari ال, tanwin, atau pelajaran lain.
const BUKAN_TANDA = 'jenis=isim';

/** Menyamakan tulisan kata di ayat dengan bentuk dasarnya: tanpa tatweel, alif sambung, dan harakat akhir. */
function polos(teks) {
  const huruf = teks.normalize('NFD').replace(/[\u0640\u0653]/g, '').replace(/^\u0671/, '').match(/\P{M}\p{M}*/gu) ?? [];
  // Tasydid di huruf pertama muncul karena melebur dengan bunyi sebelumnya.
  huruf[0] = huruf[0]?.replace('\u0651', '');
  if (huruf.length > 1) huruf.push(huruf.pop().replace(/\p{M}/gu, ''));
  return huruf.join('');
}

export function susun(r, potongan, daftarSurah = SURAH) {
  const urut = (a, b) => r.urutan.get(a) - r.urutan.get(b);
  const kosakata = new Map();
  for (const k of r.kosakata.values()) {
    for (const bentuk of [k.ar, k.ar.replace(/^\u0671ل\u0652?/, '')].map(polos)) {
      if (!kosakata.has(bentuk) || urut(k.pelajaran, kosakata.get(bentuk)) < 0) kosakata.set(bentuk, k.pelajaran);
    }
  }
  const potonganKata = new Map();
  for (const p of potongan) {
    const lokasi = p.lokasi.slice(0, p.lokasi.lastIndexOf(':'));
    if (!potonganKata.has(lokasi)) potonganKata.set(lokasi, []);
    potonganKata.get(lokasi).push(p);
  }
  const contoh = new Map();
  for (const p of r.kurikulum.pelajaran) {
    for (const c of p.contoh) for (const k of kataDi(c.lokasi, r)) if (!contoh.has(k.lokasi)) contoh.set(k.lokasi, p.id);
  }

  /** Pelajaran yang melengkapi arti semua bagian katanya, atau null. */
  const arti = (k) => {
    const utuh = kosakata.get(polos(k.teks));
    if (utuh) return utuh;
    const bagian = potonganKata.get(k.lokasi).filter((p) => p.kelas !== 'DET').map((p) => {
      // Bentuk dasar fi'il adalah madhi, jadi tidak membuktikan bentuk di ayatnya sudah diajarkan.
      const bentuk = p.peran === 'inti' && p.jenis !== 'fiil' ? [p.teks, p.lema] : [p.teks];
      return bentuk.map((b) => kosakata.get(polos(b))).filter(Boolean).sort(urut)[0];
    });
    return bagian.every(Boolean) ? bagian.sort(urut).at(-1) : null;
  };
  const tanda = (k) =>
    Object.entries(r.syarat.syarat)
      .filter(([id]) => id !== BUKAN_TANDA && penuhi(id, k, r) === true)
      .map(([, s]) => s.pelajaran)
      .sort(urut)[0];

  return {
    format: FORMAT,
    surah: daftarSurah.map((nomor) => ({
      nomor,
      kata: [...r.kata.values()].filter((k) => k.lokasi.startsWith(`${nomor}:`)).map((k) => {
        const [pelajaran, dasar] = [[arti(k), 'arti'], [tanda(k), 'tanda'], [contoh.get(k.lokasi), 'contoh'], [PELAJARAN_PILAH, 'pilah']]
          .filter(([p]) => p)
          .sort(([a], [b]) => urut(a, b))[0];
        return { lokasi: k.lokasi, teks: k.teks, pelajaran, dasar };
      }),
    })),
  };
}

/** JSON dengan satu kata per baris, supaya perubahannya mudah dibaca di diff. */
export function tulis({ format, surah }) {
  const isi = surah.map(({ nomor, kata }) =>
    `    {\n      "nomor": ${nomor},\n      "kata": [\n${kata.map((k) => `        ${JSON.stringify(k)}`).join(',\n')}\n      ]\n    }`);
  return `{\n  "format": ${format},\n  "surah": [\n${isi.join(',\n')}\n  ]\n}\n`;
}

export const susunBerkas = () => tulis(susun(bacaRujukan(), bacaTabel().potongan));
export const bacaBerkas = () => readFileSync(BERKAS, 'utf8');

if (process.argv[1] === fileURLToPath(import.meta.url)) writeFileSync(BERKAS, susunBerkas());
