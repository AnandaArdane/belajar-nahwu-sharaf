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

const JENIS = { isim: 'Isim', fiil: "Fi'il", huruf: 'Huruf' };

// “Isim” sendiri bukan tanda: isim baru dikenali dari ال, tanwin, atau pelajaran lain. Syarat `isim=` juga bukan,
// karena jenis dan jumlah isim tidak selalu terlihat dari tulisannya, misalnya ٱلَّذِينَ yang baru diajarkan di Tahap 4.
// Syarat tentang akar juga tidak, karena akarnya sering tidak terlihat.
const BUKAN_TANDA = /^(jenis=isim$|isim=|akar=|fiil=illat$|akhir=|irab=|kedudukan=|susunan=|tanda=|nashab=|tempat=)/;

/** Yang dibaca pengguna di layar Ayat setelah mengetuk katanya. */
function keterangan(id, s) {
  if (id === 'al') return `${JENIS[s.berarti]}, karena diawali ${s.sebutan}.`;
  if (id === 'tanwin') return `${JENIS[s.berarti]}, karena bertanwin.`;
  return s.padanan ? `${s.nama}, atau ${s.padanan}.` : `${JENIS[s.berarti]}.`;
}

/** Menyamakan tulisan kata di ayat dengan bentuk dasarnya: tanpa tatweel, alif sambung, dan harakat akhir. */
function polos(teks) {
  const huruf = teks.normalize('NFD').replace(/[\u0640\u0653]/g, '').replace(/^\u0671/, '').match(/\P{M}\p{M}*/gu) ?? [];
  // Tasydid di huruf pertama muncul karena melebur dengan bunyi sebelumnya.
  huruf[0] = huruf[0]?.replace('\u0651', '');
  if (huruf.length > 1) huruf.push(huruf.pop().replace(/\p{M}/gu, ''));
  return huruf.join('');
}

/** Arti ayat tanpa nomor catatan kakinya, misalnya "[9]". */
const tanpaCatatan = (arti) => arti.replace(/\[\d+\]/g, '');

export function susun(r, potongan, daftarSurah = SURAH) {
  const urut = (a, b) => r.urutan.get(a) - r.urutan.get(b);
  const kosakata = new Map();
  const catat = (bentuk, k) => {
    if (!kosakata.has(bentuk) || urut(k.pelajaran, kosakata.get(bentuk).pelajaran) < 0) kosakata.set(bentuk, k);
  };
  for (const k of r.kosakata.values()) {
    for (const bentuk of [k.ar, k.ar.replace(/^\u0671ل\u0652?/, '')].map(polos)) catat(bentuk, k);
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

  /** Pelajaran yang melengkapi arti semua bagian katanya, beserta artinya, atau null. */
  const arti = (k) => {
    // Arti yang dirujuk ke ayat yang sama didahulukan, selain itu arti pertamanya.
    const ayat = k.lokasi.slice(0, k.lokasi.lastIndexOf(':') + 1);
    const pilih = (kosa) => (kosa.arti.find((a) => a.lokasi.startsWith(ayat)) ?? kosa.arti[0])?.arti;
    const hasil = (kosa) => ({
      pelajaran: kosa.map((x) => x.pelajaran).sort(urut).at(-1),
      isi: `Artinya “${kosa.map(pilih).join(' ')}”.`,
    });
    const utuh = kosakata.get(polos(k.teks));
    if (utuh) return hasil([utuh]);
    const bagian = potonganKata.get(k.lokasi).filter((p) => p.kelas !== 'DET').map((p) => {
      // Bentuk dasar fi'il adalah madhi, jadi tidak membuktikan bentuk di ayatnya sudah diajarkan.
      const bentuk = p.peran === 'inti' && p.jenis !== 'fiil' ? [p.teks, p.lema] : [p.teks];
      return bentuk.map((b) => kosakata.get(polos(b))).filter(Boolean).sort((a, b) => urut(a.pelajaran, b.pelajaran))[0];
    });
    return bagian.every(Boolean) ? hasil(bagian) : null;
  };
  const tanda = (k) =>
    Object.entries(r.syarat.syarat)
      .filter(([id]) => !BUKAN_TANDA.test(id) && penuhi(id, k, r) === true)
      .map(([id, s]) => ({ pelajaran: s.pelajaran, isi: keterangan(id, s) }))
      .sort((a, b) => urut(a.pelajaran, b.pelajaran))[0];
  /** Jenis katanya kalau sudah diajarkan sampai [pelajaran]. Selain itu hanya disebut sebagai contoh. */
  const jenis = (k, pelajaran) => {
    const s = r.syarat.syarat[`jenis=${k.jenis}`];
    return s && urut(s.pelajaran, pelajaran) <= 0 ? `${s.nama}.` : 'Ada di contoh pelajaran ini.';
  };
  const di = (k, pelajaran) => pelajaran && { pelajaran, isi: jenis(k, pelajaran) };

  return {
    format: FORMAT,
    surah: daftarSurah.map((nomor) => ({
      nomor,
      kata: [...r.kata.values()].filter((k) => k.lokasi.startsWith(`${nomor}:`)).map((k) => {
        const [{ pelajaran, isi }, dasar] = [
          [arti(k), 'arti'],
          [tanda(k), 'tanda'],
          [di(k, contoh.get(k.lokasi)), 'contoh'],
          [di(k, PELAJARAN_PILAH), 'pilah'],
        ]
          .filter(([p]) => p)
          .sort(([a], [b]) => urut(a.pelajaran, b.pelajaran))[0];
        return { lokasi: k.lokasi, teks: k.teks, pelajaran, dasar, isi };
      }),
      arti: Object.fromEntries(
        Object.entries(r.arti)
          .filter(([lokasi]) => lokasi.startsWith(`${nomor}:`))
          .map(([lokasi, a]) => [lokasi.split(':')[1], tanpaCatatan(a.arti)]),
      ),
    })),
  };
}

/** JSON dengan satu kata per baris, supaya perubahannya mudah dibaca di diff. */
export function tulis({ format, surah }) {
  const isi = surah.map(({ nomor, kata, arti }) =>
    `    {\n      "nomor": ${nomor},\n      "kata": [\n${kata.map((k) => `        ${JSON.stringify(k)}`).join(',\n')}\n      ],\n      "arti": {\n${Object.entries(arti).map(([n, a]) => `        ${JSON.stringify(n)}: ${JSON.stringify(a)}`).join(',\n')}\n      }\n    }`);
  return `{\n  "format": ${format},\n  "surah": [\n${isi.join(',\n')}\n  ]\n}\n`;
}

export const susunBerkas = () => tulis(susun(bacaRujukan(), bacaTabel().potongan));
export const bacaBerkas = () => readFileSync(BERKAS, 'utf8');

if (process.argv[1] === fileURLToPath(import.meta.url)) writeFileSync(BERKAS, susunBerkas());
