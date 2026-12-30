// Membuat gambar acuan 390 × 844 dari berkas desain.
//   npm run ambil                 semua layar
//   npm run ambil -- Main Jalur   layar tertentu
import { existsSync, mkdirSync, readFileSync, readdirSync, rmSync, writeFileSync } from 'node:fs';
import { basename, dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { chromium } from 'playwright';
import { PNG } from 'pngjs';
import { ACUAN, LEBAR, SUMBER, TINGGI, bacaKanvas, berkasDiperlukan, daftarLayar } from './desain.mjs';
import { bacaPng, hanyaDerau } from './gambar.mjs';

const ASAL = 'http://desain.test';
// Bisa diganti untuk mencocokkan perender ini dengan perender resmi kanvas desain.
const PERENDER = process.env.PERENDER ?? join(dirname(fileURLToPath(import.meta.url)), 'perender.js');
const TUJUAN = process.env.TUJUAN ?? ACUAN;

const kanvas = bacaKanvas();
const { belumAda } = berkasDiperlukan(kanvas);
if (belumAda.length) gagal(`Berkas desain belum ada: ${belumAda.join(', ')}`);

const semua = daftarLayar(kanvas);
const diminta = process.argv.slice(2);
const asing = diminta.filter((n) => !semua.some((l) => l.nama === n));
if (asing.length) gagal(`Bukan layar acuan: ${asing.join(', ')}`);
const layar = diminta.length ? semua.filter((l) => diminta.includes(l.nama)) : semua;
const salahUkuran = layar.filter((l) => l.lebar !== LEBAR || l.tinggi !== TINGGI);
if (salahUkuran.length) gagal(`Ukuran bukan ${LEBAR} × ${TINGGI}: ${salahUkuran.map((l) => l.nama).join(', ')}`);

let diperbarui = 0;
const browser = await chromium.launch({
  // Tanpa ini, piksel di tepi lengkung berbeda sedikit setiap kali gambar dibuat ulang.
  // Petaknya dibuat lebih tinggi dari layar, supaya bagian yang tembus pandang sewarna dari atas sampai bawah.
  args: ['--disable-partial-raster', '--num-raster-threads=1', '--default-tile-width=1024', '--default-tile-height=1024'],
});
try {
  const konteks = await browser.newContext({ viewport: { width: LEBAR, height: TINGGI }, reducedMotion: 'reduce' });
  await konteks.route(`${ASAL}/**`, (rute) => {
    const nama = basename(decodeURIComponent(new URL(rute.request().url()).pathname));
    if (nama === 'support.js') return rute.fulfill({ path: PERENDER, contentType: 'text/javascript' });
    if (!nama.endsWith('.dc.html')) return rute.fulfill({ status: 404 });
    return rute.fulfill({ body: readFileSync(join(SUMBER, nama)), contentType: 'text/html; charset=utf-8' });
  });

  mkdirSync(TUJUAN, { recursive: true });
  const antrean = [...layar];
  const potretSemua = async () => {
    for (let l = antrean.shift(); l; l = antrean.shift()) await potret(konteks, l);
  };
  await Promise.all(Array.from({ length: 4 }, potretSemua));
} finally {
  await browser.close();
}

if (!diminta.length) {
  // Layar yang sudah dihapus dari desain tidak boleh tertinggal sebagai acuan.
  const sah = new Set(semua.map((l) => `${l.nama}.png`));
  for (const berkas of readdirSync(TUJUAN)) {
    if (berkas.endsWith('.png') && !sah.has(berkas)) {
      rmSync(join(TUJUAN, berkas));
      console.log(`${berkas} dihapus, layarnya tidak lagi menjadi acuan`);
    }
  }
}
console.log(`${layar.length} layar diperiksa, ${diperbarui} gambar diperbarui.`);

async function potret(konteks, l) {
  const page = await konteks.newPage();
  const galat = [];
  page.on('pageerror', (e) => galat.push(e.message));
  page.on('requestfailed', (r) => galat.push(`gagal memuat ${r.url()}`));
  await page.goto(`${ASAL}/${l.berkas}`, { waitUntil: 'networkidle' });
  await page.evaluate(() => window.desainSiap);
  // Tanpa ini, font yang gagal dimuat diam-diam diganti font bawaan sistem.
  const font = await page.evaluate(async () => {
    await document.fonts.ready;
    return [...document.fonts].map((f) => ({ nama: f.family, status: f.status }));
  });
  if (font.some((f) => f.status === 'error')) galat.push('ada font yang gagal dimuat');
  if (!font.some((f) => f.nama.includes('Readex Pro') && f.status === 'loaded')) galat.push('Readex Pro tidak dimuat');
  if (galat.length) throw new Error(`${l.nama}: ${galat.join('; ')}`);
  const baru = await page.screenshot();
  await page.close();
  const jalur = join(TUJUAN, `${l.nama}.png`);
  if (existsSync(jalur) && hanyaDerau(bacaPng(jalur), PNG.sync.read(baru))) return;
  writeFileSync(jalur, baru);
  console.log(`${l.nama}.png  ${l.judul}`);
  diperbarui++;
}

function gagal(pesan) {
  console.error(pesan);
  process.exit(1);
}
