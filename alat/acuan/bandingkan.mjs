// Membandingkan layar aplikasi dengan gambar acuan.
//   npm run bandingkan                 semua layar yang ada di test/golden
//   npm run bandingkan -- Main Jalur   layar tertentu, wajib ada
//   npm run bandingkan -- --layar <folder>
import { existsSync, mkdirSync, readFileSync, readdirSync, rmSync, writeFileSync } from 'node:fs';
import { dirname, join, relative, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { parseArgs } from 'node:util';
import { ACUAN, REPO, bacaKanvas, daftarLayar } from './desain.mjs';
import { bacaPng, bandingkan, gambarBanding } from './gambar.mjs';

const { values, positionals } = parseArgs({ allowPositionals: true, options: { layar: { type: 'string' } } });
const folder = values.layar ? resolve(values.layar) : join(REPO, 'test', 'golden');
const HASIL = join(dirname(fileURLToPath(import.meta.url)), 'hasil');
const kecuali = JSON.parse(readFileSync(join(REPO, 'desain', 'pengecualian.json'), 'utf8'));

const semua = daftarLayar(bacaKanvas());
const dikenal = new Set(semua.map((l) => l.nama));
const ada = existsSync(folder)
  ? readdirSync(folder).filter((n) => n.endsWith('.png')).map((n) => n.slice(0, -4))
  : [];
let gagal = 0;
const catatGagal = (pesan) => {
  gagal++;
  console.log(`✗ ${pesan}`);
};

rmSync(HASIL, { recursive: true, force: true });
mkdirSync(HASIL, { recursive: true });

for (const [nama, daftar] of Object.entries(kecuali)) {
  if (!dikenal.has(nama)) catatGagal(`pengecualian.json: ${nama} bukan layar acuan`);
  for (const k of daftar) {
    if (![k.x, k.y, k.lebar, k.tinggi].every(Number.isInteger) || !k.alasan) {
      catatGagal(`pengecualian.json: ${nama} harus punya x, y, lebar, tinggi, dan alasan`);
    }
  }
}

const dicek = positionals.length ? positionals : ada;
for (const nama of dicek) {
  if (!dikenal.has(nama)) {
    catatGagal(`${nama}: tidak ada layar desain dengan nama ini`);
    continue;
  }
  if (!ada.includes(nama)) {
    catatGagal(`${nama}: ${join(relative(REPO, folder), `${nama}.png`)} belum ada`);
    continue;
  }
  const acuan = bacaPng(join(ACUAN, `${nama}.png`));
  const layar = bacaPng(join(folder, `${nama}.png`));
  let daerah;
  try {
    daerah = bandingkan(acuan, layar, kecuali[nama]);
  } catch (e) {
    catatGagal(`${nama}: ${e.message}`);
    continue;
  }
  writeFileSync(join(HASIL, `${nama}.png`), gambarBanding(acuan, layar, daerah));
  const catatan = kecuali[nama]?.length ? ` (${kecuali[nama].length} daerah dikecualikan)` : '';
  if (!daerah.length) {
    console.log(`✓ ${nama}${catatan}`);
    continue;
  }
  catatGagal(`${nama}: ${daerah.length} daerah berbeda${catatan}`);
  for (const d of daerah.slice(0, 10)) {
    console.log(`    x ${d.x0}–${d.x1}, y ${d.y0}–${d.y1} (${d.luas} piksel)`);
  }
  if (daerah.length > 10) console.log(`    dan ${daerah.length - 10} daerah lain`);
}

if (!positionals.length) {
  const belum = semua.filter((l) => !ada.includes(l.nama));
  if (belum.length) console.log(`Belum ada di aplikasi: ${belum.map((l) => l.nama).join(', ')}`);
}
if (!dicek.length) catatGagal(`Tidak ada gambar layar di ${relative(REPO, folder) || folder}`);
else console.log(`Gambar perbandingan: ${relative(process.cwd(), HASIL)}/`);
process.exit(gagal ? 1 : 0);
