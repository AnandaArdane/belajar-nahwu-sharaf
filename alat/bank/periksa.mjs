// Memeriksa bank soal di data/bank. Formatnya dijelaskan di data/bank/README.md.
// Bentuk soalnya sama dengan latihan di pelajaran, jadi pemeriksaan dasarnya memakai alat/pelajaran.
import { fileURLToPath } from 'node:url';
import { memuatArti } from '../kosakata/periksa.mjs';
import { FORMAT, Konteks, panjang } from '../pelajaran/konteks.mjs';
import { bacaFolder, bacaRujukan, kataDi, kerangka } from '../pelajaran/rujukan.mjs';
import { LATIHAN, periksaBabak } from '../pelajaran/soal.mjs';

/** Jenis latihan yang boleh ada di bank. */
const JENIS = ['arti-ayat', 'pasang-arti'];

/** Potongan ayat terpanjang, tanpa harakat dan spasi. Sama dengan yang terpanjang di latihan pelajaran. */
export const BATAS_AYAT = 36;

/** Tanda yang belum boleh ditampilkan sampai fontnya diputuskan, lihat docs/teks-arab.md. */
const TANDA_TERTUNDA = /[\u06D6-\u06ED]/u;

const awalan = (lokasi) => lokasi.split(':').slice(0, 2).join(':');
/** Bentuk jamak "orang-orang" dibaca sebagai "orang", supaya cocok dengan arti "orang yang". */
const tunggal = (s) => s.replace(/(\p{L}+)-\1(?!\p{L})/giu, '$1');
const sama = (a, b) => a.toLowerCase() === b.toLowerCase();

/** Semua arti satu pilihan. Kosakata bisa punya beberapa arti, misalnya قَالَ: berkata, berfirman. */
function semuaArti(pilihan, r) {
  const kosakata = (id) => r.kosakata.get(id)?.arti.map((a) => a.arti) ?? [];
  if (typeof pilihan === 'string') return kosakata(pilihan);
  return [pilihan.teks, ...(pilihan.dari?.length === 1 ? kosakata(pilihan.dari[0]) : [])];
}

function periksaKunci(c, s, d) {
  const kunci = s.pilihan[s.jawab];
  if (typeof kunci === 'string' || !kunci.dari || !kunci.kutipan) {
    return c.catat(d, 'kunci harus ditulis dengan teks, dari, dan kutipan');
  }
  if (!s.alasan.includes(`“${kunci.kutipan}”`)) c.catat(d, 'alasan tidak memuat kutipan kuncinya');
  for (const id of kunci.dari) {
    const arti = c.r.kosakata.get(id)?.arti.map((a) => a.arti) ?? [];
    if (!arti.some((a) => memuatArti(tunggal(kunci.kutipan), a))) c.catat(d, `arti ${id} tidak ada di kutipan “${kunci.kutipan}”`);
    if (!arti.some((a) => memuatArti(kunci.teks, a))) c.catat(d, `arti ${id} tidak ada di kunci “${kunci.teks}”`);
  }
  const benar = semuaArti(kunci, c.r);
  s.pilihan.forEach((p, i) => {
    if (i === s.jawab) return;
    const bentrok = semuaArti(p, c.r).find((a) => benar.some((b) => sama(a, b)));
    if (bentrok) c.catat(`${d}.pilihan[${i}]`, `“${bentrok}” juga arti yang benar`);
  });
}

function periksaArtiAyat(c, l, di, nyala) {
  const ada = new Set();
  l.ayat.forEach((a, i) => {
    const d = `${di}.ayat[${i}]`;
    const letak = awalan(a.lokasi);
    if (ada.has(letak)) c.catat(d, `ayat ${letak} ada dua`);
    ada.add(letak);
    const teks = a.kata.join('');
    if (panjang(teks) > BATAS_AYAT) c.catat(d, `${panjang(teks)} huruf, batasnya ${BATAS_AYAT}`);
    if (TANDA_TERTUNDA.test(teks)) c.catat(d, 'ada tanda yang belum didukung font');
    if (!l.soal.some((s) => awalan(s.nyala) === letak)) c.catat(d, `ayat ${letak} tidak dipakai`);
  });
  l.soal.forEach((s, i) => {
    const d = `${di}.soal[${i}]`;
    if (nyala.has(s.nyala)) c.catat(d, `${s.nyala} sudah ditanyakan di ${nyala.get(s.nyala)}`);
    else nyala.set(s.nyala, s.id);
    if (s.pilihan[s.jawab]) periksaKunci(c, s, d);
  });
}

/** Id dan kata menyala yang sudah dipakai latihan di semua pelajaran. */
function dariPelajaran(pelajaran) {
  const soal = Object.values(pelajaran).flatMap((p) => p.latihan.flatMap((l) => l.soal));
  return {
    id: new Set(soal.map((s) => s.id)),
    nyala: new Map(soal.filter((s) => s.nyala).map((s) => [s.nyala, s.id])),
  };
}

/** Memeriksa semua berkas bank. Mengembalikan daftar masalah, kosong berarti lulus. */
export function periksaBank(bank, pelajaran, r) {
  const { id: idDipakai, nyala } = dariPelajaran(pelajaran);
  return Object.entries(bank).flatMap(([nama, b]) => {
    const beri = (masalah) => masalah.map((m) => `data/bank/${nama} ${m}`);
    if (b?.format !== FORMAT) return beri([`format ${b?.format} tidak dikenal, seharusnya ${FORMAT}`]);
    if (!pelajaran[`${b.id}.json`]) return beri([`pelajaran ${b.id} tidak ada`]);
    const c = new Konteks(r, b.id);
    if (nama !== `${b.id}.json`) c.catat('id', 'nama berkas harus sama dengan id');
    try {
      c.bidang(b, 'bank', ['format', 'id', 'latihan']);
      if (c.daftar(b.latihan, 'latihan')) {
        b.latihan.forEach((l, i) => {
          const di = `latihan[${i}]`;
          if (!JENIS.includes(l?.jenis)) return c.catat(di, `jenis ${l?.jenis} belum boleh ada di bank`);
          periksaBabak(c, l, di, LATIHAN);
          for (const { id } of l.soal) {
            if (!id?.startsWith('bank-')) c.catat(di, `id ${id} harus diawali bank-`);
            if (idDipakai.has(id)) c.catat(di, `id ${id} sudah dipakai di berkas lain`);
          }
          if (l.jenis === 'arti-ayat') periksaArtiAyat(c, l, di, nyala);
        });
      }
    } catch (e) {
      if (!(e instanceof TypeError)) throw e;
      c.catat('berkas', `bentuknya salah, pemeriksaan terhenti (${e.message})`);
    }
    for (const id of c.id) idDipakai.add(id);
    return beri(c.masalah);
  });
}

/**
 * Apakah soal arti di ayat juga jelas kalau dibalik: artinya disebut, lalu katanya dicari di ayat.
 * Yang lolos: satu kata tanpa awalan, di potongan paling banyak 10 kata, artinya hanya sekali di terjemahan
 * ayatnya, dan tidak ada kata lain di potongan itu yang memuat huruf kosakata dengan arti yang sama.
 */
export function bisaDicari(soal, latihan, r) {
  const { dari, teks } = soal.pilihan[soal.jawab];
  const letak = awalan(soal.nyala);
  const ayat = latihan.ayat.find((a) => awalan(a.lokasi) === letak);
  if (soal.nyala.includes('-') || dari.length !== 1 || ayat.kata.length > 10) return false;
  const kata = r.arti[letak].arti.replace(/\[\d+\]/g, '').toLowerCase().match(/[\p{L}\p{M}’‘ʻ-]+/gu).join(' ');
  if (` ${kata} `.split(` ${teks.toLowerCase()} `).length !== 2) return false;
  const arti = semuaArti(dari[0], r);
  const seartinya = [...r.kosakata.values()].filter((k) => k.arti.some((a) => arti.includes(a.arti)));
  const lain = kataDi(ayat.lokasi, r).filter((k) => k.lokasi !== soal.nyala);
  return !lain.some((k) => seartinya.some((x) => kerangka(k.teks).includes(kerangka(x.ar))));
}

/** Jumlah soal setiap pelajaran: dari pelajarannya, dari bank, dan yang bisa dibalik. */
export function hitung(bank, pelajaran, r) {
  return r.kurikulum.pelajaran
    .filter((p) => pelajaran[`${p.id}.json`] && p.tahap === 1)
    .map(({ id }) => {
      const jumlah = (b) => (b?.latihan ?? []).reduce((n, l) => n + l.soal.length, 0);
      const ayat = (bank[`${id}.json`]?.latihan ?? []).filter((l) => l.jenis === 'arti-ayat');
      return {
        id,
        pelajaran: jumlah(pelajaran[`${id}.json`]),
        bank: jumlah(bank[`${id}.json`]),
        dicari: ayat.reduce((n, l) => n + l.soal.filter((s) => bisaDicari(s, l, r)).length, 0),
      };
    });
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  const r = bacaRujukan();
  const pelajaran = bacaFolder('data/pelajaran/');
  const bank = bacaFolder('data/bank/');
  const masalah = periksaBank(bank, pelajaran, r);
  if (masalah.length) {
    console.error(masalah.join('\n'));
    console.error(`${masalah.length} masalah`);
    process.exit(1);
  }
  let total = 0;
  for (const h of hitung(bank, pelajaran, r)) {
    total += h.pelajaran + h.bank;
    console.log(`${h.id}: ${h.pelajaran} di pelajaran, ${h.bank} di bank (${h.dicari} bisa dibalik), tersedia ${total}`);
  }
  console.log(`Lulus: ${Object.keys(bank).length} berkas bank soal.`);
}
