// Halaman teori sebelum penjelasan: arti, ciri-ciri, lebih dalam dengan uraiannya, lalu coba sendiri.
import { BATAS } from './konteks.mjs';

/** Yang dijelaskan. Istilahnya bisa diketuk, dan sebutan pertamanya wajib ditautkan. */
const kalimat = (c, s, di, maks) => c.teks(s, di, { maks, tautan: true });

/** Label singkat. Istilah boleh ditautkan, dan wajib kalau belum diajarkan. */
const label = (c, s, di, maks) => c.teks(s, di, { maks, tautan: true, wajib: false });

/** Baris berisi keterangan dan contohnya. Tanpa kata berarti baru dipelajari nanti. */
function baris(c, b, di, wajibKata) {
  if (!c.bidang(b, di, wajibKata ? ['teks', 'ket', 'kata'] : ['teks', 'ket'], ['kata'])) return;
  label(c, b.teks, `${di}.teks`, BATAS.teoriBaris);
  label(c, b.ket, `${di}.ket`, BATAS.teoriKet);
  if (b.kata !== undefined) c.kata(b.kata, `${di}.kata`, { maks: BATAS.arabDaftar });
}

function periksaArti(c, a, di) {
  if (!c.bidang(a, di, ['kartu', 'catatan'])) return;
  kalimat(c, a.catatan, `${di}.catatan`, BATAS.teoriCatatan);
  if (!c.daftar(a.kartu, `${di}.kartu`, 1, 2)) return;
  a.kartu.forEach((k, i) => {
    const d = `${di}.kartu[${i}]`;
    if (!c.bidang(k, d, ['nama', 'kata', 'arti', 'isi'])) return;
    c.teks(k.nama, `${d}.nama`, { maks: BATAS.sebutan });
    // Contoh dari kitab dipakai kalau contohnya di al-Quran diperselisihkan, seperti maf'ul ma'ah.
    c.kata(k.kata, `${d}.kata`, { maks: BATAS.arabDaftar, contohBentuk: 'tanpaAyat' });
    c.teks(k.arti, `${d}.arti`, { maks: BATAS.teoriArti });
    kalimat(c, k.isi, `${d}.isi`, BATAS.teoriIsi);
  });
}

function periksaCiri(c, a, di) {
  if (!c.bidang(a, di, ['grup', 'awas'])) return;
  kalimat(c, a.awas, `${di}.awas`, BATAS.teoriCatatan);
  if (!c.daftar(a.grup, `${di}.grup`, 1, 2)) return;
  a.grup.forEach((g, i) => {
    const d = `${di}.grup[${i}]`;
    if (!c.bidang(g, d, ['judul', 'baris'])) return;
    c.teks(g.judul, `${d}.judul`, { maks: BATAS.jalur });
    if (c.daftar(g.baris, `${d}.baris`, 1, 4)) g.baris.forEach((b, n) => baris(c, b, `${d}.baris[${n}]`, true));
  });
  const jumlah = a.grup.reduce((n, g) => n + (g?.baris?.length ?? 0), 0);
  if (jumlah > 4) c.catat(di, `${jumlah} ciri, paling banyak 4 supaya muat di satu layar`);
}

function periksaDalam(c, a, di) {
  if (!c.bidang(a, di, ['judul', 'isi', 'baris', 'rujukan'])) return;
  c.teks(a.judul, `${di}.judul`, { maks: BATAS.jalur });
  kalimat(c, a.isi, `${di}.isi`, BATAS.isi);
  if (c.daftar(a.baris, `${di}.baris`, 2, 5)) a.baris.forEach((b, i) => baris(c, b, `${di}.baris[${i}]`, false));
  // Nama bab di kitab boleh menyebut istilah yang belum diajarkan.
  if (typeof a.rujukan !== 'string' || !a.rujukan.trim()) c.catat(`${di}.rujukan`, 'belum diisi');
  else if (a.rujukan.length > BATAS.rujukan) c.catat(`${di}.rujukan`, `${a.rujukan.length} huruf, batasnya ${BATAS.rujukan}`);
}

const urai = (c, s, di) => c.teks(s, di, { maks: BATAS.uraiIsi, tautan: true, bentuk: true });
const namaUrai = (c, s, di, maks) => c.teks(s, di, { maks, bentuk: true });
const kataUrai = (c, k, di, maks = BATAS.uraiAyat) => c.kata(k, di, { maks, contohBentuk: true });

function paragraf(c, d, di) {
  if (c.daftar(d, di, 1, 3)) d.forEach((p, i) => urai(c, p, `${di}[${i}]`));
}

/** Baris uraian. Katanya boleh beberapa, atau tidak ada. */
function barisUrai(c, daftar, di, maks) {
  if (!c.daftar(daftar, di, 2, maks)) return;
  daftar.forEach((b, i) => {
    const d = `${di}[${i}]`;
    if (!c.bidang(b, d, ['teks'], ['ket', 'kata'])) return;
    c.teks(b.teks, `${d}.teks`, { maks: BATAS.uraiJudul, tautan: true, wajib: false, bentuk: true });
    if (b.ket !== undefined) c.teks(b.ket, `${d}.ket`, { maks: 80, tautan: true, wajib: false, bentuk: true });
    if (b.kata !== undefined && c.daftar(b.kata, `${d}.kata`, 1, 3)) b.kata.forEach((k, n) => kataUrai(c, k, `${d}.kata[${n}]`, 24));
  });
}

/** Jenis uraian. Tampilannya didaftarkan di `_uraian` dan `IsiUraian` di aplikasi. */
export const URAIAN = {
  bayangan(c, u, di) {
    if (c.bidang(u, di, ['jenis', 'judul', 'isi'])) paragraf(c, u.isi, `${di}.isi`);
  },
  dasar(c, u, di) {
    if (!c.bidang(u, di, ['jenis', 'judul', 'isi'], ['baris'])) return;
    paragraf(c, u.isi, `${di}.isi`);
    if (u.baris !== undefined) barisUrai(c, u.baris, `${di}.baris`, 8);
  },
  langkah(c, u, di) {
    if (!c.bidang(u, di, ['jenis', 'judul', 'isi', 'baris'])) return;
    urai(c, u.isi, `${di}.isi`);
    barisUrai(c, u.baris, `${di}.baris`, 5);
  },
  tabel(c, u, di) {
    if (!c.bidang(u, di, ['jenis', 'judul', 'isi', 'grup']) || !c.daftar(u.grup, `${di}.grup`, 1, 3)) return;
    urai(c, u.isi, `${di}.isi`);
    u.grup.forEach((g, i) => {
      const d = `${di}.grup[${i}]`;
      if (!c.bidang(g, d, ['baris'], ['nama']) || !c.daftar(g.baris, `${d}.baris`, 1, 6)) return;
      if (g.nama !== undefined) namaUrai(c, g.nama, `${d}.nama`, BATAS.jalur);
      g.baris.forEach((b, n) => {
        const e = `${d}.baris[${n}]`;
        if (!c.bidang(b, e, ['nama', 'arti', 'kata', 'baca'])) return;
        namaUrai(c, b.nama, `${e}.nama`, BATAS.teoriBaris);
        namaUrai(c, b.arti, `${e}.arti`, BATAS.teoriKet);
        namaUrai(c, b.baca, `${e}.baca`, BATAS.uraiBaca);
        kataUrai(c, b.kata, `${e}.kata`, 24);
      });
    });
  },
  bedah(c, u, di) {
    if (!c.bidang(u, di, ['jenis', 'judul', 'isi', 'baris', 'penutup'], ['ayat'])) return;
    urai(c, u.isi, `${di}.isi`);
    urai(c, u.penutup, `${di}.penutup`);
    const ayat = u.ayat !== undefined && kataUrai(c, u.ayat, `${di}.ayat`);
    if (!c.daftar(u.baris, `${di}.baris`, 2, 6)) return;
    u.baris.forEach((b, i) => {
      const d = `${di}.baris[${i}]`;
      if (!c.bidang(b, d, ['arti', 'baca', 'kata'])) return;
      namaUrai(c, b.arti, `${d}.arti`, BATAS.uraiJudul);
      namaUrai(c, b.baca, `${d}.baca`, BATAS.uraiBaca);
      const kata = kataUrai(c, b.kata, `${d}.kata`, 24);
      // Yang dibedah harus kata dari ayat yang tampil di atasnya.
      if (ayat && kata?.some((k) => !ayat.includes(k))) c.catat(`${d}.kata`, `bukan bagian dari ${u.ayat.lokasi}`);
    });
  },
  keliru(c, u, di) {
    if (!c.bidang(u, di, ['jenis', 'judul', 'baris']) || !c.daftar(u.baris, `${di}.baris`, 1, 3)) return;
    u.baris.forEach((b, i) => {
      const d = `${di}.baris[${i}]`;
      if (!c.bidang(b, d, ['salah', 'benar'])) return;
      urai(c, b.salah, `${d}.salah`);
      urai(c, b.benar, `${d}.benar`);
    });
  },
};

/** Penjelasan panjang, satu halaman masing-masing. Tabel selalu didahului penjelasannya. */
function periksaUraian(c, daftar, di) {
  if (!c.daftar(daftar, di, 3)) return;
  daftar.forEach((u, i) => {
    const d = `${di}[${i}]`;
    if (!Object.hasOwn(URAIAN, u?.jenis)) return c.catat(`${d}.jenis`, `${u?.jenis} tidak dikenal`);
    c.teks(u.judul, `${d}.judul`, { maks: BATAS.uraiJudul });
    URAIAN[u.jenis](c, u, d);
    if (u.jenis === 'tabel' && !['dasar', 'tabel'].includes(daftar[i - 1]?.jenis)) c.catat(d, 'tabel harus didahului penjelasannya');
  });
  for (const wajib of ['bayangan', 'bedah', 'keliru']) {
    if (!daftar.some((u) => u?.jenis === wajib)) c.catat(di, `${wajib} belum ada`);
  }
}

/** Pilihan yang diketuk: tulisan Indonesia, kata Arab, atau kata Arab dengan keterangannya. */
function periksaUbin(c, r, di) {
  if (!c.daftar(r.ubin, `${di}.ubin`, 2, 6)) return;
  // Selain empat, ubinnya tiga per baris.
  if (r.ubin.length === 5) c.catat(`${di}.ubin`, 'berisi 5, barisnya tidak penuh');
  const kata = r.ubin.map((x, i) => {
    const d = `${di}.ubin[${i}]`;
    if (!c.bidang(x, d, x?.kata === undefined ? ['teks'] : ['kata'], ['teks'])) return null;
    if (x.teks !== undefined) c.teks(x.teks, `${d}.teks`, { maks: BATAS.pilihan });
    return x.kata === undefined ? null : c.kata(x.kata, `${d}.kata`, { maks: BATAS.arabDaftar, contohBentuk: true });
  });
  const tulisan = r.ubin.map((x) => x?.kata?.teks ?? x?.kata?.bentuk ?? x?.kata?.kosakata ?? x?.teks);
  if (new Set(tulisan).size !== tulisan.length) c.catat(`${di}.ubin`, 'ada pilihan yang sama');
  return kata;
}

function periksaBenar(c, r, ubin, di) {
  if (!c.daftar(r.benar, `${di}.benar`) || !ubin) return;
  for (const n of r.benar) c.nomor(n, ubin, `${di}.benar`);
  if (new Set(r.benar).size !== r.benar.length) c.catat(`${di}.benar`, 'ada nomor yang berulang');
  if (r.benar.length >= ubin.length) c.catat(`${di}.benar`, 'semua pilihannya benar');
  // Kalau bisa diperiksa dengan data, kuncinya harus sama.
  if (r.syarat === undefined || !c.syarat(r.syarat, di)) return;
  ubin.forEach((kata, i) => {
    if (kata?.length !== 1) return c.catat(`${di}.ubin[${i}]`, 'dengan syarat, isinya harus satu kata dari ayat');
    if (c.uji(r.syarat, kata[0], `${di}.ubin[${i}]`) !== r.benar.includes(i)) {
      c.catat(`${di}.benar`, `ubin ${i} tidak cocok dengan ${r.syarat} menurut data`);
    }
  });
}

const umum = (c, r, di) => {
  for (const [b, maks] of [['minta', BATAS.teoriMinta], ['ajak', BATAS.teoriMinta], ['nama', BATAS.sebutan], ['isi', BATAS.umpan]]) {
    c.teks(r[b], `${di}.${b}`, { maks, bentuk: true });
  }
  if (r.salah !== undefined) c.teks(r.salah, `${di}.salah`, { maks: BATAS.umpan, bentuk: true });
  if (r.kata !== undefined) c.kata(r.kata, `${di}.kata`, { maks: BATAS.arabDaftar, contohBentuk: true });
};
const WAJIB = ['minta', 'ajak', 'nama', 'isi'];

/** Jenis coba sendiri. Tampilannya didaftarkan di `CobaSendiri` di aplikasi. */
export const COBA = {
  // Yang kedua boleh memakai ubin yang sama dengan yang pertama.
  ubin(c, a, di) {
    let ubin;
    a.ronde.forEach((r, i) => {
      const d = `${di}.ronde[${i}]`;
      if (!c.bidang(r, d, [...WAJIB, 'benar', 'salah', ...(i ? [] : ['ubin'])], ['ubin', 'kata', 'syarat'])) return;
      umum(c, r, d);
      if (r.ubin !== undefined) ubin = periksaUbin(c, r, d);
      periksaBenar(c, r, ubin, d);
    });
  },
  // Yang pertama selalu benar. Yang kedua harus kitab yang sama.
  kitab(c, a, di) {
    a.ronde.forEach((r, i) => {
      const d = `${di}.ronde[${i}]`;
      if (c.bidang(r, d, [...WAJIB, ...(i ? ['salah'] : [])], ['kata'])) umum(c, r, d);
    });
  },
};

export function periksaTeori(c, t, di) {
  if (!c.bidang(t, di, ['arti', 'ciri', 'dalam', 'uraian', 'coba'])) return;
  periksaArti(c, t.arti, `${di}.arti`);
  periksaCiri(c, t.ciri, `${di}.ciri`);
  periksaDalam(c, t.dalam, `${di}.dalam`);
  periksaUraian(c, t.uraian, `${di}.uraian`);
  const d = `${di}.coba`;
  if (!c.bidang(t.coba, d, ['jenis', 'judul', 'ronde'])) return;
  c.teks(t.coba.judul, `${d}.judul`, { maks: BATAS.jalur });
  if (!Object.hasOwn(COBA, t.coba.jenis)) return c.catat(`${d}.jenis`, `${t.coba.jenis} tidak dikenal`);
  if (c.daftar(t.coba.ronde, `${d}.ronde`, 2, 3)) COBA[t.coba.jenis](c, t.coba, d);
}
