// Letak berkas desain dan daftar layar yang menjadi acuan.
import { readFileSync, existsSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

export const REPO = join(dirname(fileURLToPath(import.meta.url)), '..', '..');
export const SUMBER = join(REPO, 'desain', 'project');
export const ACUAN = join(REPO, 'desain', 'acuan');
export const LEBAR = 390;
export const TINGGI = 844;

// Halaman kanvas yang bukan acuan, lihat CLAUDE.md. Halaman baru otomatis ikut menjadi acuan.
const BUKAN_ACUAN = ['huruf', 'tanda', 'lama', 'pembuka', 'pengantar'];
// Pilihan yang tidak dipakai. Papannya sehalaman dengan yang dipilih: JudulBesar dan JudulRingkas untuk
// halaman awal pelajaran, TandaB untuk font tanda baca al-Quran, dan BaruA serta BaruJelas untuk kata baru.
const PAPAN_BUKAN_ACUAN = /^(SatuBesar|Tanda(Kini|A|C)$|Baru(Kini|B|C))/;

export function bacaKanvas(folder = SUMBER) {
  return JSON.parse(readFileSync(join(folder, 'canvas.json'), 'utf8'));
}

// Layar tanpa `page` berada di halaman pertama.
export function daftarLayar(kanvas) {
  const pertama = kanvas.pages?.[0]?.id;
  return Object.entries(kanvas.boards)
    .map(([berkas, b]) => ({
      nama: berkas.replace(/\.dc\.html$/, ''),
      berkas,
      judul: b.title ?? '',
      halaman: b.page ?? pertama,
      lebar: b.w,
      tinggi: b.h,
    }))
    .filter((l) => !BUKAN_ACUAN.includes(l.halaman) && !PAPAN_BUKAN_ACUAN.test(l.nama));
}

// Layar acuan beserta komponen yang dipakainya lewat <dc-import>.
// `belumAda` berisi berkas yang dirujuk tetapi tidak ada di folder.
export function berkasDiperlukan(kanvas, folder = SUMBER) {
  const antrean = daftarLayar(kanvas).map((l) => l.berkas);
  const perlu = new Set();
  const belumAda = [];
  while (antrean.length) {
    const berkas = antrean.pop();
    if (perlu.has(berkas)) continue;
    perlu.add(berkas);
    const jalur = join(folder, berkas);
    if (!existsSync(jalur)) {
      belumAda.push(berkas);
      continue;
    }
    for (const [, nama] of readFileSync(jalur, 'utf8').matchAll(/<dc-import\b[^>]*?\sname="([^"]+)"/g)) {
      antrean.push(`${nama}.dc.html`);
    }
  }
  return { perlu, belumAda };
}
