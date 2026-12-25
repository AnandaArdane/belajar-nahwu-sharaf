// Memeriksa data/materi, data/pelajaran, data/penutup, dan contoh di kurikulum.
// Formatnya dijelaskan di data/pelajaran/README.md.
import { fileURLToPath } from 'node:url';
import { BATAS, FORMAT, Konteks } from './konteks.mjs';
import { bacaFolder, bacaRujukan, kataDi, rapikanIstilah } from './rujukan.mjs';
import { CEK, LATIHAN, periksaBabak } from './soal.mjs';

const WARNA = ['netral', 'isim', 'fiil', 'huruf'];

const VISUAL = {
  kata: (c, v, di) => {
    c.bidang(v, di, ['jenis', 'kata']);
    c.kata(v.kata, `${di}.kata`);
  },
  daftar: (c, v, di) => baris(c, v, di, 3, true),
  banding: (c, v, di) => baris(c, v, di, 2, false),
  geser: (c, v, di) => {
    c.bidang(v, di, ['jenis', 'kata', 'baris']);
    c.kata(v.kata, `${di}.kata`);
    if (!c.daftar(v.baris, `${di}.baris`, 2, 2)) return;
    v.baris.forEach((b, i) => {
      if (!c.bidang(b, `${di}.baris[${i}]`, ['label', 'teks'])) return;
      c.teks(b.label, `${di}.baris[${i}].label`, { maks: BATAS.pilihan });
      c.teks(b.teks, `${di}.baris[${i}].teks`, { maks: BATAS.pilihan });
    });
  },
};

/** Baris berisi kata. Tanpa label, layarnya menampilkan letak ayatnya. */
function baris(c, v, di, jumlah, bolehTanpaLabel) {
  c.bidang(v, di, ['jenis', 'baris']);
  if (!c.daftar(v.baris, `${di}.baris`, jumlah, jumlah)) return;
  v.baris.forEach((b, i) => {
    const d = `${di}.baris[${i}]`;
    if (!c.bidang(b, d, bolehTanpaLabel ? ['kata'] : ['label', 'kata'], ['label'])) return;
    if (b.label !== undefined) c.teks(b.label, `${d}.label`, { maks: BATAS.pilihan });
    c.kata(b.kata, `${d}.kata`, { maks: BATAS.arabDaftar });
  });
}

function periksaRingkasan(c, r, di) {
  if (!c.bidang(r, di, ['judul', 'baris', 'isi'], ['selain', 'nanti'])) return;
  c.teks(r.judul, `${di}.judul`, { maks: BATAS.judul });
  c.teks(r.isi, `${di}.isi`, { maks: BATAS.isi, tautan: true });
  if (r.nanti !== undefined) c.teks(r.nanti, `${di}.nanti`, { maks: BATAS.isi, tautan: true });
  const isi = c.daftar(r.baris, `${di}.baris`, 1, 4) ? r.baris.map((b, i) => [b, `${di}.baris[${i}]`]) : [];
  if (r.selain !== undefined) isi.push([r.selain, `${di}.selain`]);
  for (const [b, d] of isi) {
    if (!c.bidang(b, d, ['kata', 'teks'])) continue;
    c.kata(b.kata, `${d}.kata`, { maks: BATAS.arabDaftar });
    c.teks(b.teks, `${d}.teks`, { maks: 48 });
  }
}

/** Berkas yang bentuknya jauh berbeda tetap dilaporkan sebagai masalah, bukan membuat pemeriksa berhenti. */
function jalankan(c, periksa) {
  try {
    periksa();
  } catch (e) {
    if (!(e instanceof TypeError)) throw e;
    c.catat('berkas', `bentuknya salah, pemeriksaan terhenti (${e.message})`);
  }
  return c.masalah;
}

/** Memeriksa satu berkas pelajaran. Mengembalikan daftar masalah, kosong berarti lulus. */
export function periksaPelajaran(p, r) {
  if (p?.format !== FORMAT) return [`format ${p?.format} tidak dikenal, seharusnya ${FORMAT}`];
  const rencana = r.kurikulum.pelajaran.find((x) => x.id === p.id);
  if (!rencana) return [`pelajaran ${p.id} tidak ada di kurikulum`];
  const c = new Konteks(r, p.id);
  return jalankan(c, () => {
    c.bidang(p, 'pelajaran', ['format', 'id', 'judul', 'warna', 'langkah', 'cek', 'latihan'], ['ringkasan', 'sebutan']);
    if (p.judul !== rencana.judul) c.catat('judul', `berbeda dari kurikulum (${rencana.judul})`);
    if (p.sebutan !== undefined) c.teks(p.sebutan, 'sebutan', { maks: BATAS.sebutan });
    if (!WARNA.includes(p.warna)) c.catat('warna', `${p.warna} tidak dikenal`);
    if (c.daftar(p.langkah, 'langkah', 3, 3)) {
      p.langkah.forEach((l, i) => {
        const di = `langkah[${i}]`;
        if (!c.bidang(l, di, ['judul', 'isi', 'visual'])) return;
        c.teks(l.judul, `${di}.judul`, { maks: BATAS.judul });
        c.teks(l.isi, `${di}.isi`, { maks: BATAS.isi, tautan: true });
        if (!Object.hasOwn(VISUAL, l.visual?.jenis ?? '')) c.catat(`${di}.visual`, `jenis ${l.visual?.jenis} belum terdaftar`);
        else VISUAL[l.visual.jenis](c, l.visual, `${di}.visual`);
      });
    }
    periksaBabak(c, p.cek, 'cek', CEK, 5);
    if (rencana.kunci === 'Otomatis' && p.cek?.rujukan !== undefined) {
      c.catat('cek', 'kuncinya Otomatis di kurikulum, jadi harus memakai syarat');
    }
    if (p.ringkasan !== undefined) periksaRingkasan(c, p.ringkasan, 'ringkasan');
    if (c.daftar(p.latihan, 'latihan', 0)) p.latihan.forEach((b, i) => periksaBabak(c, b, `latihan[${i}]`, LATIHAN));
  });
}

/** Memeriksa satu berkas penutup tahap. Semua materi tahap itu dianggap sudah diajarkan. */
export function periksaPenutup(p, r) {
  if (p?.format !== FORMAT) return [`format ${p?.format} tidak dikenal, seharusnya ${FORMAT}`];
  const terakhir = r.kurikulum.pelajaran.filter((x) => x.tahap === p.tahap).at(-1);
  if (!terakhir) return [`tahap ${p.tahap} tidak ada di kurikulum`];
  const c = new Konteks(r, terakhir.id);
  return jalankan(c, () => {
    c.bidang(p, 'penutup', ['format', 'tahap', 'latihan']);
    if (c.daftar(p.latihan, 'latihan')) p.latihan.forEach((b, i) => periksaBabak(c, b, `latihan[${i}]`, LATIHAN));
  });
}

/** Istilah, syarat, dan nama surah. */
export function periksaMateri(r) {
  const salah = Object.entries({ istilah: r.istilah, syarat: r.syarat, surah: r.surah })
    .filter(([, isi]) => isi.format !== FORMAT)
    .map(([nama, isi]) => `${nama}: format ${isi.format} tidak dikenal, seharusnya ${FORMAT}`);
  if (salah.length) return salah;
  // Istilah boleh menjelaskan materi yang belum sampai, jadi semua materi dianggap sudah diajarkan.
  const c = new Konteks(r, r.kurikulum.pelajaran.at(-1).id);
  const diKurikulum = new Map(r.kurikulum.pelajaran.flatMap((p) => p.istilah_baru.map((i) => [rapikanIstilah(i), p.id])));
  for (const [id, i] of Object.entries(r.istilah.istilah)) {
    const di = `istilah.${id}`;
    if (!/^[a-z]+$/.test(id)) c.catat(di, 'id hanya boleh huruf kecil');
    if (!c.bidang(i, di, ['nama', 'pelajaran', ...(i.arti || i.contoh ? ['arti', 'contoh'] : [])], ['umum', 'dikenalkan'])) continue;
    if (!r.urutan.has(i.pelajaran)) c.catat(di, `pelajaran ${i.pelajaran} tidak ada di kurikulum`);
    for (const b of ['umum', 'dikenalkan']) if (i[b] !== undefined && i[b] !== true) c.catat(di, `${b} hanya boleh true`);
    const seharusnya = diKurikulum.get(rapikanIstilah(i.nama));
    if (seharusnya && seharusnya !== i.pelajaran) c.catat(di, `di kurikulum diajarkan di ${seharusnya}`);
    if (!i.arti) continue;
    c.teks(i.arti, `${di}.arti`, { maks: BATAS.isi });
    if (!c.daftar(i.contoh, `${di}.contoh`, 1, 4)) continue;
    i.contoh.forEach((x, n) => {
      if (!c.bidang(x, `${di}.contoh[${n}]`, ['kata'], ['label'])) return;
      c.kata(x.kata, `${di}.contoh[${n}].kata`, { maks: BATAS.arabDaftar });
      if (x.label !== undefined) c.teks(x.label, `${di}.contoh[${n}].label`, { maks: BATAS.pilihan });
    });
  }
  for (const [id, s] of Object.entries(r.syarat.syarat)) {
    const di = `syarat.${id}`;
    if (!/^(al|tanwin|[a-z]+=[a-z0-9-]+)$/.test(id)) c.catat(di, 'syarat tidak dikenal');
    if (!c.bidang(s, di, ['nama', 'pelajaran'], ['berarti'])) continue;
    if (!r.urutan.has(s.pelajaran)) c.catat(di, `pelajaran ${s.pelajaran} tidak ada di kurikulum`);
  }
  return c.masalah;
}

/** Contoh di kurikulum harus sama persis dengan ayatnya, dengan atau tanpa tanda waqaf. */
export function periksaKurikulum(r) {
  const masalah = [];
  for (const p of r.kurikulum.pelajaran) {
    for (const { lokasi, teks } of p.contoh) {
      const kata = kataDi(lokasi, r);
      const polos = kata?.map((k) => k.teks).join(' ');
      const lengkap = kata?.map((k) => (k.tanda === '-' ? k.teks : `${k.teks} ${k.tanda}`)).join(' ');
      if (!kata) masalah.push(`${p.id}: lokasi ${lokasi} tidak ada`);
      else if (teks !== polos && teks !== lengkap) masalah.push(`${p.id}: ${teks} tidak sama dengan ${lokasi} (${polos})`);
    }
  }
  return masalah;
}

export function periksaSemua(r, pelajaran, penutup) {
  const beri = (nama, masalah) => masalah.map((m) => `${nama} ${m}`);
  const materi = periksaMateri(r);
  if (materi.length) return beri('data/materi', materi);
  return [
    ...beri('kurikulum', periksaKurikulum(r)),
    ...Object.entries(pelajaran).flatMap(([n, p]) => [
      ...(n === `${p?.id}.json` ? [] : [`data/pelajaran/${n} namanya harus sama dengan id`]),
      ...beri(`data/pelajaran/${n}`, periksaPelajaran(p, r)),
    ]),
    ...Object.entries(penutup).flatMap(([n, p]) => [
      ...(n === `tahap-${p?.tahap}.json` ? [] : [`data/penutup/${n} namanya harus sama dengan tahapnya`]),
      ...beri(`data/penutup/${n}`, periksaPenutup(p, r)),
    ]),
  ];
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  const r = bacaRujukan();
  const pelajaran = bacaFolder('data/pelajaran/');
  const penutup = bacaFolder('data/penutup/');
  const masalah = periksaSemua(r, pelajaran, penutup);
  if (masalah.length) {
    console.error(masalah.join('\n'));
    console.error(`${masalah.length} masalah`);
    process.exit(1);
  }
  const contoh = r.kurikulum.pelajaran.reduce((n, p) => n + p.contoh.length, 0);
  console.log(`Lulus: ${Object.keys(pelajaran).length} pelajaran, ${Object.keys(penutup).length} penutup, ${contoh} contoh kurikulum.`);
}
