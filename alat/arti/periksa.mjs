// Memeriksa data/arti/arti-ayat.json: formatnya, kelengkapannya terhadap daftar
// surah Tanzil, dan apakah semua ayat contoh di kurikulum punya arti.
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

export const FORMAT = 1;
export const akar = new URL('../../', import.meta.url);

export function bacaJumlahAyat(xml) {
  return [...xml.matchAll(/<sura index="(\d+)" ayas="(\d+)"/g)].map((m) => [Number(m[1]), Number(m[2])]);
}

/** Ayat yang dipakai contoh pelajaran, misalnya "2:30:2-3" menjadi "2:30". */
export function ayatContoh(kurikulum, tahapTerakhir = Infinity) {
  const ayat = new Set();
  for (const p of kurikulum.pelajaran) {
    if (p.tahap > tahapTerakhir) continue;
    for (const { lokasi } of p.contoh) {
      if (!/^\d+:\d+(:\d+(-\d+)?)?$/.test(lokasi)) throw new Error(`Lokasi tidak dikenal di ${p.id}: ${lokasi}`);
      ayat.add(lokasi.split(':', 2).join(':'));
    }
  }
  return [...ayat];
}

/** Mengembalikan daftar masalah. Kosong berarti lulus. */
export function periksa(data, jumlahAyat, kurikulum) {
  if (data.format !== FORMAT) return [`Format ${data.format} tidak dikenal, seharusnya ${FORMAT}`];
  const masalah = [];
  for (const k of ['nama', 'kunci', 'versi', 'tautan']) {
    if (!data.sumber?.[k]) masalah.push(`sumber.${k} kosong`);
  }
  const seharusnya = new Set(jumlahAyat.flatMap(([s, n]) => Array.from({ length: n }, (_, i) => `${s}:${i + 1}`)));
  for (const k of seharusnya) {
    const a = data.ayat[k];
    if (!a) masalah.push(`${k} tidak ada`);
    else if (typeof a.arti !== 'string' || !a.arti.trim()) masalah.push(`${k} artinya kosong`);
  }
  for (const k of Object.keys(data.ayat)) if (!seharusnya.has(k)) masalah.push(`${k} bukan ayat`);
  for (const k of ayatContoh(kurikulum)) if (!data.ayat[k]?.arti) masalah.push(`Ayat contoh ${k} belum punya arti`);
  return masalah;
}

export const baca = (jalur) => readFileSync(new URL(jalur, akar), 'utf8');

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  const data = JSON.parse(baca('data/arti/arti-ayat.json'));
  const kurikulum = JSON.parse(baca('kurikulum/kurikulum.json'));
  const masalah = periksa(data, bacaJumlahAyat(baca('data/sumber/tanzil/quran-data.xml')), kurikulum);
  if (masalah.length) {
    console.error(masalah.join('\n'));
    process.exit(1);
  }
  console.log(`Lulus: ${Object.keys(data.ayat).length} ayat punya arti, versi ${data.sumber.versi}.`);
  console.log(`Ayat contoh Tahap 1–4: ${ayatContoh(kurikulum, 4).length}. Semua tahap: ${ayatContoh(kurikulum).length}.`);
}
