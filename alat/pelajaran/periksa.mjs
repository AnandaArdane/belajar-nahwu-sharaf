// Memeriksa data/materi, data/pelajaran, data/penutup, dan contoh di kurikulum.
// Formatnya dijelaskan di data/pelajaran/README.md.
import { fileURLToPath } from 'node:url';
import { memuatKata } from '../kosakata/periksa.mjs';
import { hurufKata } from './akar.mjs';
import { BATAS, FORMAT, Konteks, panjang } from './konteks.mjs';
import { bacaFolder, bacaRujukan, kataDi, rapikanIstilah } from './rujukan.mjs';
import { CEK, DITANYA, LATIHAN, periksaBabak } from './soal.mjs';
import { periksaTeori } from './teori.mjs';

const WARNA = ['netral', 'isim', 'fiil', 'huruf'];

/**
 * Kata di penjelasan dan ringkasan, yang diberi label “Baru” kalau kosakatanya diajarkan di pelajaran ini.
 * Kata dari ayat menyebut kosakatanya di `dari`. Daftar kosong berarti kata itu memang bukan kosakata baru.
 */
function kataBerlabel(c, w, di, pilihan = {}) {
  const dariAyat = w?.lokasi !== undefined;
  c.kata(w, di, { ...pilihan, boleh: dariAyat ? ['dari'] : [] });
  if (!dariAyat || typeof w.teks !== 'string') return;
  if (w.dari === undefined) {
    const baru = [...c.r.kosakata.values()].filter((k) => k.pelajaran === c.sampai && memuatKata(w.teks, k.ar));
    if (baru.length) c.catat(di, `${w.teks} memuat kosakata baru, isi dari: ${JSON.stringify(baru.map((k) => k.id))}, atau [] kalau bukan`);
  } else if (c.daftar(w.dari, `${di}.dari`, 0)) {
    for (const id of w.dari) {
      const k = c.kosakata(id, `${di}.dari`);
      if (k && !memuatKata(w.teks, k.ar)) c.catat(`${di}.dari`, `${k.ar} tidak ada di ${w.teks}`);
    }
  }
}

const VISUAL = {
  kata: (c, v, di) => {
    c.bidang(v, di, ['jenis', 'kata']);
    kataBerlabel(c, v.kata, `${di}.kata`);
  },
  daftar: (c, v, di) => baris(c, v, di, 3, true),
  banding: (c, v, di) => baris(c, v, di, 2, false),
  geser: (c, v, di) => {
    c.bidang(v, di, ['jenis', 'kata', 'baris']);
    kataBerlabel(c, v.kata, `${di}.kata`);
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
    kataBerlabel(c, b.kata, `${d}.kata`, { maks: BATAS.arabDaftar });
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
    // Kartu `selain` tidak berlabel, karena kata barunya sudah berlabel di penjelasan.
    (b === r.selain ? (...x) => c.kata(...x) : (...x) => kataBerlabel(c, ...x))(b.kata, `${d}.kata`, { maks: BATAS.arabDaftar });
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
  const c = new Konteks(r, p.id, { berTooltip: true });
  return jalankan(c, () => {
    c.bidang(p, 'pelajaran', ['format', 'id', 'judul', 'gambaran', 'poin', 'warna', 'teori', 'langkah', 'cek', 'latihan'], ['kata', 'pendek', 'ringkasan', 'sebutan']);
    // Kurikulum memakai apostrof lengkung, sedangkan berkas pelajaran memakai yang lurus.
    if (p.judul !== rencana.judul.replace(/[’‘]/g, "'")) c.catat('judul', `berbeda dari kurikulum (${rencana.judul})`);
    // Judul yang sudah pendek dipakai apa adanya.
    c.teks(p.pendek ?? p.judul, 'pendek', { maks: BATAS.pendek });
    c.teks(p.gambaran, 'gambaran', { maks: BATAS.gambaran });
    if (c.daftar(p.poin, 'poin', 3, 3)) p.poin.forEach((b, i) => c.teks(b, `poin[${i}]`, { maks: BATAS.poin }));
    if (p.kata !== undefined) c.kata(p.kata, 'kata');
    if (p.sebutan !== undefined) c.teks(p.sebutan, 'sebutan', { maks: BATAS.sebutan });
    if (!WARNA.includes(p.warna)) c.catat('warna', `${p.warna} tidak dikenal`);
    if (p.teori !== undefined) periksaTeori(c, p.teori, 'teori');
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

/**
 * Hasil penutup: ayat utuh dengan terjemahannya. Yang ditandai harus tepat kata yang ditanyakan di latihannya,
 * termasuk kata yang tulisannya sama di ayat lain.
 */
function periksaHasil(c, h, latihan, di) {
  if (!c.bidang(h, di, ['isi', 'ayat'])) return;
  c.teks(h.isi, `${di}.isi`, { maks: BATAS.umpan });
  if (!c.daftar(h.ayat, `${di}.ayat`)) return;
  const ditanya = new Set(
    latihan.flatMap((l) => l.soal.flatMap((s) => DITANYA[l.jenis]?.(s) ?? [])).flatMap((x) => kataDi(x, c.r) ?? []).map((k) => k.teks),
  );
  h.ayat.forEach((a, i) => {
    const d = `${di}.ayat[${i}]`;
    if (!c.bidang(a, d, ['lokasi', 'kata', 'tandai', 'arti'])) return;
    if (!/^\d+:\d+$/.test(a.lokasi)) return c.catat(d, 'harus satu ayat utuh');
    const kata = [...c.ayat([{ lokasi: a.lokasi, kata: a.kata }], d).values()];
    if (!kata.length) return;
    // Nomor catatan kaki seperti [8] tidak ikut ditampilkan.
    if (a.arti !== c.r.arti[a.lokasi]?.arti.replace(/\[\d+\]/g, '')) c.catat(d, `arti ${a.lokasi} tidak sama dengan terjemahannya`);
    const tandai = kata.flatMap((k, n) => (ditanya.has(k.teks) ? [n] : []));
    if (JSON.stringify(a.tandai) !== JSON.stringify(tandai)) c.catat(d, `tandai menurut latihannya: ${tandai.join(', ') || 'tidak ada'}`);
  });
}

/** Memeriksa satu berkas penutup tahap. Semua materi tahap itu dianggap sudah diajarkan. */
export function periksaPenutup(p, r) {
  if (p?.format !== FORMAT) return [`format ${p?.format} tidak dikenal, seharusnya ${FORMAT}`];
  const terakhir = r.kurikulum.pelajaran.filter((x) => x.tahap === p.tahap).at(-1);
  if (!terakhir) return [`tahap ${p.tahap} tidak ada di kurikulum`];
  const c = new Konteks(r, terakhir.id, { berTooltip: true });
  return jalankan(c, () => {
    c.bidang(p, 'penutup', ['format', 'tahap', 'judul', 'latihan', 'hasil']);
    c.teks(p.judul, 'judul', { maks: BATAS.penutup });
    if (!c.daftar(p.latihan, 'latihan')) return;
    p.latihan.forEach((b, i) => periksaBabak(c, b, `latihan[${i}]`, LATIHAN));
    periksaHasil(c, p.hasil, p.latihan, 'hasil');
  });
}

/** Istilah, syarat, dan nama surah. */
export function periksaMateri(r) {
  const salah = Object.entries({ istilah: r.istilah, syarat: r.syarat, surah: r.surah, bentuk: r.bentuk })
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
      // Contoh dari kitab boleh dipakai kalau contohnya di al-Quran diperselisihkan, seperti maf'ul ma'ah.
      c.kata(x.kata, `${di}.contoh[${n}].kata`, { maks: BATAS.arabDaftar, contohBentuk: 'tanpaAyat' });
      if (x.label !== undefined) c.teks(x.label, `${di}.contoh[${n}].label`, { maks: BATAS.pilihan });
    });
  }
  for (const [teks, alasan] of Object.entries(r.bentuk.tanpaAyat ?? {})) {
    if (!c.bentukAda(teks)) c.catat(`tanpaAyat.${teks}`, 'belum ada di bentuk');
    if (typeof alasan !== 'string' || !alasan.trim()) c.catat(`tanpaAyat.${teks}`, 'alasannya belum diisi');
  }
  const semuaBentuk = ['bentuk', 'wazan'].flatMap((b) => Object.entries(r.bentuk[b] ?? {}).map(([t, x]) => [b, t, x]));
  for (const [bidang, teks, rujukan] of semuaBentuk) {
    const di = `${bidang}.${teks}`;
    if (bidang === 'wazan' && !/ف.*ع.*ل/u.test(teks)) c.catat(di, 'bukan pola ف ع ل');
    if (typeof rujukan !== 'string' || !rujukan.trim()) c.catat(di, 'rujukannya belum diisi');
    if (!/\p{Script=Arabic}/u.test(teks)) c.catat(di, 'bukan tulisan Arab');
  }
  for (const [id, s] of Object.entries(r.syarat.syarat)) {
    const di = `syarat.${id}`;
    if (!/^(al|tanwin|[a-z]+=[a-z0-9-]+)$/.test(id)) c.catat(di, 'syarat tidak dikenal');
    if (!c.bidang(s, di, ['nama', 'pelajaran', ...(id.startsWith('jenis=') ? ['padanan'] : []), ...(id.startsWith('akar=') && id !== 'akar=illat' ? ['akar'] : []), ...(id.startsWith('kedudukan=') ? ['kedudukan'] : []), ...(id === 'fiil=mutaaddi' ? ['lazim'] : []), ...(id === 'susunan=dua-maful' ? ['ganda'] : [])], ['berarti', 'bentuk', 'sebutan', 'menempel', ...(id.startsWith('kedudukan=') ? ['kaidah'] : [])])) continue;
    if (s.kedudukan !== undefined && ![...r.irab.values()].some((x) => x.kedudukan === s.kedudukan)) c.catat(di, `kedudukan ${s.kedudukan} tidak ada di data`);
    if (s.kaidah !== undefined && c.bidang(s.kaidah, `${di}.kaidah`, ['teks', 'rujukan'])) {
      // Dikutip dari kitabnya tanpa harakat.
      if (!/^[\p{Script=Arabic} ]+$/u.test(s.kaidah.teks) || /\p{M}/u.test(s.kaidah.teks)) c.catat(`${di}.kaidah`, 'harus tulisan Arab tanpa harakat');
      if (panjang(s.kaidah.teks) > BATAS.kaidah) c.catat(`${di}.kaidah`, `${panjang(s.kaidah.teks)} huruf, batasnya ${BATAS.kaidah}`);
      if (!String(s.kaidah.rujukan).trim()) c.catat(`${di}.kaidah`, 'rujukannya belum diisi');
    }
    if (s.bentuk !== undefined && !/^[a-z]+=[a-z0-9-]+(;[a-z]+=[a-z0-9-]+)+$/.test(s.bentuk)) c.catat(di, `bentuk ${s.bentuk} salah tulis`);
    if (s.akar !== undefined && !r.seakar.has(s.akar)) c.catat(di, `akar ${s.akar} tidak ada di data`);
    if (s.menempel !== undefined && s.menempel !== true) c.catat(di, 'menempel hanya boleh true');
    if (!r.urutan.has(s.pelajaran)) c.catat(di, `pelajaran ${s.pelajaran} tidak ada di kurikulum`);
  }
  return c.masalah;
}

/**
 * Jalur belajar harus memuat semua pelajaran setiap tahapnya, berurutan. Latihan
 * satu sesi hanya ada di pelajaran terakhirnya.
 */
export function periksaJalur(j, pelajaran, r) {
  if (j?.format !== FORMAT) return [`format ${j?.format} tidak dikenal, seharusnya ${FORMAT}`];
  const c = new Konteks(r, r.kurikulum.pelajaran.at(-1).id);
  return jalankan(c, () => {
    if (!c.bidang(j, 'jalur', ['format', 'tahap']) || !c.daftar(j.tahap, 'tahap')) return;
    j.tahap.forEach((t, i) => {
      const di = `tahap[${i}]`;
      if (!c.bidang(t, di, ['nomor', 'nama', 'isi', 'sesi'], ['warna']) || !c.daftar(t.sesi, `${di}.sesi`)) return;
      const rencana = r.kurikulum.tahap[i];
      if (t.nomor !== rencana?.no) return c.catat(di, `nomornya harus ${rencana?.no}`);
      c.teks(t.nama, `${di}.nama`, { maks: BATAS.tahap });
      c.teks(t.isi, `${di}.isi`, { maks: BATAS.jalur });
      if (!rapikanIstilah(rencana.nama).startsWith(rapikanIstilah(t.nama))) c.catat(`${di}.nama`, `berbeda dari kurikulum (${rencana.nama})`);
      if (t.warna !== undefined && !WARNA.includes(t.warna)) c.catat(`${di}.warna`, `${t.warna} tidak dikenal`);
      t.sesi.forEach((s, n) => {
        const d = `${di}.sesi[${n}]`;
        if (!c.bidang(s, d, ['judul', 'pelajaran'], ['pendek']) || !c.daftar(s.pelajaran, `${d}.pelajaran`)) return;
        c.teks(s.judul, `${d}.judul`, { maks: BATAS.jalur });
        if (s.pendek !== undefined) c.teks(s.pendek, `${d}.pendek`, { maks: BATAS.pendek });
        else if (s.pelajaran.length > 1 && s.pelajaran.every((id) => pelajaran[`${id}.json`])) {
          c.catat(`${d}.pendek`, 'belum ada, padahal pelajarannya lebih dari satu');
        }
        for (const id of s.pelajaran) {
          const p = pelajaran[`${id}.json`];
          const terakhir = id === s.pelajaran.at(-1);
          if (p && terakhir !== p.latihan?.length > 0) {
            c.catat(d, terakhir ? `${id} menutup sesi, jadi harus punya latihan` : `latihan ${id} tidak akan tampil, pindahkan ke ${s.pelajaran.at(-1)}`);
          }
        }
      });
      const isi = t.sesi.flatMap((s) => s.pelajaran).join(' ');
      const seharusnya = r.kurikulum.pelajaran.filter((p) => p.tahap === t.nomor).map((p) => p.id).join(' ');
      if (isi !== seharusnya) c.catat(di, `pelajarannya harus ${seharusnya}`);
    });
    for (const n of Object.keys(pelajaran)) {
      const id = n.replace('.json', '');
      if (!j.tahap.some((t) => t.sesi.some((s) => s.pelajaran.includes(id)))) c.catat('tahap', `pelajaran ${id} tidak ada di jalur`);
    }
  });
}

/** Jenis latihan pelajaran yang sengaja tidak ada di layar “Mau latihan apa?”, karena tidak ada di desainnya. */
const TANPA_PILIHAN = ['arti-ayat', 'bedah'];

/** Banyaknya kata di setiap gaya kartu, dan apakah bagiannya harus ditandai. Sama dengan `GayaPilihan`. */
const GAYA = {
  tanda: { kata: 1, tandai: true },
  isim: { kata: 1, tandai: true },
  fiil: { kata: 1, tandai: true },
  huruf: { kata: 1, tandai: true },
  bentuk: { kata: 1, tandai: true },
  jenis: { kata: 0 },
  pasangan: { kata: 2 },
  harakat: { kata: 1, tandai: true },
  akar: { kata: 1, tandai: true },
  kata: { kata: 1 },
};

function periksaKartu(c, kartu, di) {
  if (!c.bidang(kartu, di, ['gaya', 'kata'])) return;
  if (!Object.hasOwn(GAYA, kartu.gaya)) return c.catat(`${di}.gaya`, `${kartu.gaya} tidak dikenal`);
  const gaya = GAYA[kartu.gaya];
  if (!c.daftar(kartu.kata, `${di}.kata`, gaya.kata, gaya.kata)) return;
  kartu.kata.forEach((k, i) => {
    const d = `${di}.kata[${i}]`;
    const kata = c.kata(k, d, { maks: BATAS.arabDaftar });
    if (gaya.tandai && !k?.tandai) c.catat(d, 'bagian yang ditandai belum diisi');
    else if (kartu.gaya === 'akar' && kata) {
      const huruf = k.tandai.map((n) => hurufKata(k.bagian?.[n] ?? '').join('')).join(' ');
      if (kata.length !== 1 || huruf !== kata[0].akar) c.catat(d, `yang ditandai harus huruf akarnya, ${kata[0].akar}`);
    }
  });
}

/**
 * Pilihan di layar “Mau latihan apa?”. Setiap latihan di pelajaran harus masuk tepat satu pilihan yang sudah
 * punya kartu, dan tahapnya harus tahap pertama yang memuatnya.
 */
export function periksaPilihan(l, pelajaran, r) {
  if (l?.format !== FORMAT) return [`format ${l?.format} tidak dikenal, seharusnya ${FORMAT}`];
  const c = new Konteks(r, r.kurikulum.pelajaran.at(-1).id);
  return jalankan(c, () => {
    if (!c.bidang(l, 'latihan', ['format', 'latihan']) || !c.daftar(l.latihan, 'latihan')) return;
    l.latihan.forEach((p, i) => {
      const di = `latihan[${i}]`;
      if (!c.bidang(p, di, ['tahap', 'judul', 'isi'], ['jenis', 'cari', 'kartu'])) return;
      if (!r.kurikulum.tahap.some((t) => t.no === p.tahap)) c.catat(`${di}.tahap`, `${p.tahap} tidak ada di kurikulum`);
      c.teks(p.judul, `${di}.judul`, { maks: BATAS.pilihan });
      c.teks(p.isi, `${di}.isi`, { maks: BATAS.jalur });
      if (p.jenis !== undefined && (typeof p.jenis !== 'string' || !p.jenis)) c.catat(`${di}.jenis`, 'salah tulis');
      if (p.cari !== undefined && (p.jenis !== 'buru' || !WARNA.includes(p.cari))) c.catat(`${di}.cari`, `${p.cari} tidak dikenal`);
      if (p.kartu !== undefined) periksaKartu(c, p.kartu, `${di}.kartu`);
    });
    const pertama = new Map();
    for (const { id, tahap } of r.kurikulum.pelajaran) {
      for (const x of pelajaran[`${id}.json`]?.latihan ?? []) {
        if (TANPA_PILIHAN.includes(x.jenis)) continue;
        const cocok = l.latihan.filter(
          (p) => p.jenis === x.jenis && (p.cari === undefined || x.syarat?.every((s) => r.syarat.syarat[s]?.berarti === p.cari)),
        );
        if (cocok.length !== 1) c.catat('latihan', `latihan ${x.jenis} di ${id} harus masuk satu pilihan, sekarang ${cocok.length}`);
        else if (!pertama.has(cocok[0])) pertama.set(cocok[0], { id, tahap });
      }
    }
    for (const [p, { id, tahap }] of pertama) {
      if (!p.kartu) c.catat(p.judul, `sudah dipakai di ${id}, jadi harus punya kartu`);
      if (p.tahap !== tahap) c.catat(p.judul, `tahapnya harus ${tahap}, karena pertama dipakai di ${id}`);
    }
  });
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
    ...beri('data/materi/jalur.json', periksaJalur(r.jalur, pelajaran, r)),
    ...beri('data/materi/latihan.json', periksaPilihan(r.latihan, pelajaran, r)),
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
