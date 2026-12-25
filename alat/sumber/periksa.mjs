// Memeriksa data/materi/sumber.json: semua data dan huruf yang dipakai harus
// tercantum di layar Sumber data.
import { existsSync, readFileSync, readdirSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

const AKAR = new URL('../../', import.meta.url);
const BIDANG = ['isi', 'nama', 'lisensi', 'tautan', 'berkas'];

const bacaJson = (berkas) => JSON.parse(readFileSync(new URL(berkas, AKAR), 'utf8'));

/** Folder data asli dan berkas huruf di repo. */
export function bacaRepo() {
  const isi = (folder) => readdirSync(new URL(folder, AKAR), { withFileTypes: true });
  return {
    wajib: [
      ...isi('data/sumber/').filter((f) => f.isDirectory()).map((f) => `data/sumber/${f.name}`),
      ...isi('aset/font/').filter((f) => /\.(ttf|otf)$/i.test(f.name)).map((f) => `aset/font/${f.name}`),
    ],
    ada: (berkas) => existsSync(new URL(berkas, AKAR)),
    versiArti: bacaJson('data/arti/arti-ayat.json').sumber.versi,
  };
}

/** Daftar masalah. Kosong kalau semuanya benar. */
export function periksa(data, { wajib, ada, versiArti }) {
  if (data.format !== 1) return [`format ${data.format} tidak dikenal`];
  if (!Array.isArray(data.sumber) || !data.sumber.length) return ['sumber kosong'];
  const masalah = [];
  const tercantum = new Set();
  data.sumber.forEach((s, i) => {
    const di = `sumber[${i}]`;
    for (const b of Object.keys(s)) if (!BIDANG.includes(b)) masalah.push(`${di}: bidang ${b} tidak dikenal`);
    for (const b of BIDANG.slice(0, 4)) {
      if (typeof s[b] !== 'string' || !s[b].trim()) masalah.push(`${di}: ${b} belum diisi`);
    }
    if (typeof s.tautan === 'string' && !/^https:\/\/[^\s/]+/.test(s.tautan)) {
      masalah.push(`${di}: tautan harus diawali https://`);
    }
    if (!Array.isArray(s.berkas) || !s.berkas.length) return masalah.push(`${di}: berkas belum diisi`);
    for (const b of s.berkas) {
      if (tercantum.has(b)) masalah.push(`${di}: ${b} tercantum dua kali`);
      tercantum.add(b);
      if (!ada(b)) masalah.push(`${di}: ${b} tidak ada`);
    }
    if (s.berkas.includes('data/sumber/quranenc') && s.lisensi !== `versi ${versiArti}`) {
      masalah.push(`${di}: versinya harus ${versiArti}, sama dengan data/arti`);
    }
  });
  for (const b of wajib) if (!tercantum.has(b)) masalah.push(`${b} belum tercantum`);
  return masalah;
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  const data = bacaJson('data/materi/sumber.json');
  const masalah = periksa(data, bacaRepo());
  for (const m of masalah) console.error(m);
  if (masalah.length) process.exit(1);
  console.log(`${data.sumber.length} sumber tercantum`);
}
