// Memeriksa tabel yang tersimpan terhadap berkas sumber.
import { readFileSync } from 'node:fs';
import { pathToFileURL } from 'node:url';
import { AKAR_REPO, bacaMorfologi, bacaTanzil } from './sumber.mjs';
import { bacaTsv, KOLOM_KATA, KOLOM_POTONGAN, susun } from './tabel.mjs';

const JENIS = new Set(['isim', 'fiil', 'huruf', 'muqattaah']);
const AKAR = /^(?:[?-]|[ء-غف-ي](?: [ء-غف-ي]){2,3})$/u;
const BENTUK = /^(?:-|[a-z]+=[a-z0-9-]+(?:;[a-z]+=[a-z0-9-]+)*)$/;

/** Mengembalikan daftar masalah. Kosong berarti lulus. */
export function periksa({ kata, potongan }, tanzil, morfologi) {
  const masalah = [];

  // 1. Teks: menyambung kembali semua kata dan tandanya harus menghasilkan ayat yang sama persis.
  const ayat = new Map();
  for (const k of kata) {
    const [surah, nomor, urutan] = k.lokasi.split(':');
    const kunci = `${surah}:${nomor}`;
    if (!ayat.has(kunci)) ayat.set(kunci, []);
    const isi = ayat.get(kunci);
    if (Number(urutan) !== isi.length + 1) masalah.push(`${k.lokasi}: nomor kata tidak urut`);
    isi.push(k.tanda === '-' ? k.teks : `${k.teks} ${k.tanda}`);
  }
  for (const [kunci, teks] of tanzil) {
    if (ayat.get(kunci)?.join(' ') !== teks) masalah.push(`${kunci}: teks berbeda dari Tanzil`);
  }
  for (const kunci of ayat.keys()) if (!tanzil.has(kunci)) masalah.push(`${kunci}: ayat tidak ada`);

  // 2. Setiap kata punya jenis, akar, dan bentuk, dan sama dengan inti di tabel potongan.
  const milik = new Map();
  for (const p of potongan) {
    const lokasi = p.lokasi.slice(0, p.lokasi.lastIndexOf(':'));
    if (!milik.has(lokasi)) milik.set(lokasi, []);
    milik.get(lokasi).push(p);
    if (!JENIS.has(p.jenis)) masalah.push(`${p.lokasi}: jenis salah`);
    if (!AKAR.test(p.akar)) masalah.push(`${p.lokasi}: akar salah`);
    if (!BENTUK.test(p.bentuk)) masalah.push(`${p.lokasi}: bentuk salah`);
    if (p.jenis === 'fiil' && (/^[?-]$/.test(p.akar) || !/^waktu=.*jumlah=/.test(p.bentuk))) {
      masalah.push(`${p.lokasi}: fi'il tanpa akar, waktu, atau pelaku`);
    }
  }
  for (const k of kata) {
    const bagian = milik.get(k.lokasi) ?? [];
    const inti = bagian.filter((p) => p.peran === 'inti');
    if (!inti.length) masalah.push(`${k.lokasi}: tidak punya inti`);
    if (bagian.map((p) => p.teks).join('') !== k.teks) masalah.push(`${k.lokasi}: potongan berbeda`);
    for (const kolom of ['jenis', 'akar', 'bentuk']) {
      if (inti.map((p) => p[kolom]).join('+') !== k[kolom]) masalah.push(`${k.lokasi}: ${kolom} berbeda`);
    }
  }
  if (milik.size !== kata.length) masalah.push('Ada potongan tanpa kata');

  // 3. Setiap baris morfologi terpakai tepat sekali, dengan tag yang sama.
  const asal = new Map(potongan.map((p) => [p.asal, p.kelas]));
  if (potongan.length !== morfologi.length) masalah.push('Jumlah potongan berbeda dari sumber');
  for (const b of morfologi) {
    const lokasi = `${b.ayat}:${b.kata}:${b.potongan}`;
    if (asal.get(lokasi) !== b.tag) masalah.push(`${lokasi}: baris morfologi tidak terpakai`);
  }

  // 4. Tabel yang tersimpan sama dengan hasil penyusunan ulang.
  const ulang = susun(tanzil, morfologi);
  if (JSON.stringify(ulang) !== JSON.stringify({ kata, potongan })) {
    masalah.push('Tabel berbeda dari hasil penyusunan ulang. Jalankan npm run susun');
  }
  return masalah;
}

export function bacaTabel(folder = `${AKAR_REPO}data/olahan`) {
  return {
    kata: bacaTsv(readFileSync(`${folder}/kata.tsv`, 'utf8'), KOLOM_KATA),
    potongan: bacaTsv(readFileSync(`${folder}/potongan.tsv`, 'utf8'), KOLOM_POTONGAN),
  };
}

if (import.meta.url === pathToFileURL(process.argv[1]).href) {
  const tabel = bacaTabel();
  const tanzil = bacaTanzil();
  const masalah = periksa(tabel, tanzil, bacaMorfologi());
  if (masalah.length) {
    console.error(masalah.slice(0, 20).join('\n'));
    console.error(`${masalah.length} masalah`);
    process.exit(1);
  }
  console.log(`Lulus: ${tanzil.size} ayat, ${tabel.kata.length} kata, ${tabel.potongan.length} potongan`);
}
