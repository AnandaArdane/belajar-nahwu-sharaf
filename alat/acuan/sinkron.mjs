// Menyalin berkas desain yang berubah ke desain/project.
//   npm run sinkron -- <daftar> <folder unduhan>
// Daftar: teks apa pun yang memuat pasangan path project/... dan sha256-nya (boleh 12 karakter pertama),
// misalnya hasil list_files. Cukup tulis berkas yang baru atau berubah; yang tidak ditulis dianggap tetap. Berkas unduhan dikenali dari sha256, jadi namanya bebas.
import { createHash } from 'node:crypto';
import { copyFileSync, existsSync, mkdirSync, readFileSync, readdirSync, rmSync, statSync } from 'node:fs';
import { basename, join } from 'node:path';
import { SUMBER, bacaKanvas, berkasDiperlukan } from './desain.mjs';

const [berkasDaftar, unduhan] = process.argv.slice(2);
if (!berkasDaftar || !unduhan) {
  console.error('Pemakaian: npm run sinkron -- <daftar> <folder unduhan>');
  process.exit(1);
}

const sha = (jalur) => createHash('sha256').update(readFileSync(jalur)).digest('hex');
const daftar = new Map();
for (const [, path, hash] of readFileSync(berkasDaftar, 'utf8').matchAll(
  /project\/([\w.-]+\.dc\.html|canvas\.json)\b.*?\b([0-9a-f]{12,64})\b/g,
)) {
  daftar.set(path, hash);
}
const tersedia = readdirSync(unduhan)
  .map((n) => join(unduhan, n))
  .filter((j) => statSync(j).isFile())
  .map((jalur) => ({ jalur, hash: sha(jalur) }));

mkdirSync(SUMBER, { recursive: true });
const kurang = new Set();
let dianggapTetap = 0;
function perbarui(path) {
  const hash = daftar.get(path);
  const tujuan = join(SUMBER, path);
  if (!hash && existsSync(tujuan)) return void dianggapTetap++;
  if (!hash) return kurang.add(`${path} (tidak ada di daftar)`);
  if (existsSync(tujuan) && sha(tujuan).startsWith(hash)) return;
  const sumber = tersedia.find((t) => t.hash.startsWith(hash));
  if (!sumber) return kurang.add(path);
  copyFileSync(sumber.jalur, tujuan);
  console.log(`diperbarui: ${path}`);
}

perbarui('canvas.json');
if (!kurang.size) {
  // Komponen yang diimpor baru diketahui setelah berkas pengimpornya disalin.
  const sudah = new Set();
  let perlu;
  do {
    perlu = [...berkasDiperlukan(bacaKanvas()).perlu].filter((b) => !sudah.has(b));
    for (const b of perlu) {
      sudah.add(b);
      perbarui(b);
    }
  } while (perlu.length);
  for (const b of readdirSync(SUMBER)) {
    if (b !== 'canvas.json' && !sudah.has(basename(b))) {
      rmSync(join(SUMBER, b));
      console.log(`dihapus, tidak lagi dipakai acuan: ${b}`);
    }
  }
}
if (kurang.size) {
  console.error(`Belum diunduh:\n${[...kurang].map((k) => `  project/${k}`).join('\n')}`);
  process.exit(1);
}
console.log('desain/project sudah sama dengan daftar.');
if (dianggapTetap) console.log(`${dianggapTetap} berkas tidak ada di daftar, jadi dianggap tetap.`);
