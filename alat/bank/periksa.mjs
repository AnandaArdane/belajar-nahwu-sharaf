// Memeriksa bank soal di data/bank. Formatnya dijelaskan di data/bank/README.md.
// Bentuk soalnya sama dengan latihan di pelajaran, jadi pemeriksaan dasarnya memakai alat/pelajaran.
import { fileURLToPath } from 'node:url';
import { memuatArti } from '../kosakata/periksa.mjs';
import { FORMAT, Konteks, panjang } from '../pelajaran/konteks.mjs';
import { bacaFolder, bacaRujukan } from '../pelajaran/rujukan.mjs';
import { LATIHAN, periksaBabak } from '../pelajaran/soal.mjs';

/** Jenis latihan yang boleh ada di bank. */
const JENIS = ['arti-ayat', 'pasang-arti', 'pilih-arab', 'cari-arti', 'buru', 'kenapa', 'kembar'];

/** Jenis yang jawabannya i'rab atau bentuk kata, jadi wajib menyebut kitab rujukannya. Isinya ayat yang dipakai dan yang ditanyakan. */
const BERUJUKAN = {
  buru: (s, l) => ({ ayat: s.ayat.map((a) => a.lokasi), tanya: `${[...l.syarat].sort().join(' ')} di ${s.ayat.map((a) => a.lokasi).join(', ')}` }),
  kenapa: (s) => ({ ayat: [s.kata.lokasi], tanya: `akhir kata ${s.kata.lokasi}` }),
  kembar: (s) => {
    const lokasi = s.pilihan.map((p) => p.lokasi);
    return { ayat: lokasi, tanya: `kembar ${[...lokasi].sort().join(' dan ')}` };
  },
};

/** Kitab i'rab yang dipakai mencocokkan jawaban. Alamatnya ada di data/bank/README.md. */
export const KITAB = ["I'rabul Qur'an, ad-Da'as", 'al-Jadwal, Mahmud Shafi'];

/** Potongan ayat terpanjang, tanpa harakat dan spasi. Sama dengan yang terpanjang di latihan pelajaran. */
export const BATAS_AYAT = 36;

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
    if (!arti.some((a) => memuatArti(kunci.kutipan, a) || memuatArti(tunggal(kunci.kutipan), a))) c.catat(d, `arti ${id} tidak ada di kutipan “${kunci.kutipan}”`);
    if (!arti.some((a) => memuatArti(kunci.teks, a))) c.catat(d, `arti ${id} tidak ada di kunci “${kunci.teks}”`);
  }
  const benar = semuaArti(kunci, c.r);
  s.pilihan.forEach((p, i) => {
    if (i === s.jawab) return;
    const bentrok = semuaArti(p, c.r).find((a) => benar.some((b) => sama(a, b)));
    if (bentrok) c.catat(`${d}.pilihan[${i}]`, `“${bentrok}” juga arti yang benar`);
  });
}

/** Batas yang berlaku untuk setiap ayat di bank. */
function periksaTampil(c, d, kata) {
  const teks = kata.join('');
  if (panjang(teks) > BATAS_AYAT) c.catat(d, `${panjang(teks)} huruf, batasnya ${BATAS_AYAT}`);
}

/** Satu kata hanya dicari sekali di seluruh bank. */
function periksaCari(c, l, di, dicari) {
  l.soal.forEach((s, i) => {
    const d = `${di}.soal[${i}]`;
    periksaTampil(c, d, s.ayat.kata);
    if (dicari.has(s.cari)) c.catat(d, `${s.cari} sudah dicari di ${dicari.get(s.cari)}`);
    else dicari.set(s.cari, s.id);
  });
}

function periksaArtiAyat(c, l, di, nyala) {
  const ada = new Set();
  l.ayat.forEach((a, i) => {
    const d = `${di}.ayat[${i}]`;
    const letak = awalan(a.lokasi);
    if (ada.has(letak)) c.catat(d, `ayat ${letak} ada dua`);
    ada.add(letak);
    periksaTampil(c, d, a.kata);
    if (!l.soal.some((s) => awalan(s.nyala) === letak)) c.catat(d, `ayat ${letak} tidak dipakai`);
  });
  l.soal.forEach((s, i) => {
    const d = `${di}.soal[${i}]`;
    if (nyala.has(s.nyala)) c.catat(d, `${s.nyala} sudah ditanyakan di ${nyala.get(s.nyala)}`);
    else nyala.set(s.nyala, s.id);
    if (s.pilihan[s.jawab]) periksaKunci(c, s, d);
  });
}

/** Setiap soal i'rab menyebut kitab dan ayatnya, dan pertanyaannya belum ada di tempat lain. */
function periksaRujukan(c, l, di, ditanya) {
  l.soal.forEach((s, i) => {
    const d = `${di}.soal[${i}]`;
    const { ayat, tanya } = BERUJUKAN[l.jenis](s, l);
    const nomor = [...new Set(ayat.map(awalan))].join(', ');
    if (!KITAB.some((k) => s.rujukan === `${k} ${nomor}`)) c.catat(d, `rujukan harus berisi kitab yang dikenal dan ayat ${nomor}`);
    if (ditanya.has(tanya)) c.catat(d, `${tanya} sudah ditanyakan di ${ditanya.get(tanya)}`);
    else ditanya.set(tanya, s.id);
  });
}

/** Rujukan hanya ada di bank, jadi dilepas sebelum diperiksa dengan aturan latihan pelajaran. */
const tanpaRujukan = (l) => ({ ...l, soal: l.soal.map(({ rujukan, ...s }) => s) });

/** Id dan kata menyala yang sudah dipakai latihan di semua pelajaran. */
function dariPelajaran(pelajaran, penutup) {
  const soal = Object.values(pelajaran).flatMap((p) => p.latihan.flatMap((l) => l.soal));
  return {
    id: new Set(soal.map((s) => s.id)),
    nyala: new Map(soal.filter((s) => s.nyala).map((s) => [s.nyala, s.id])),
    ditanya: new Map([...Object.values(pelajaran), ...Object.values(penutup)].flatMap((p) => p.latihan)
      .filter((l) => BERUJUKAN[l.jenis])
      .flatMap((l) => l.soal.map((s) => [BERUJUKAN[l.jenis](s, l).tanya, s.id]))),
  };
}

/** Memeriksa semua berkas bank. Mengembalikan daftar masalah, kosong berarti lulus. */
export function periksaBank(bank, pelajaran, penutup, r) {
  const { id: idDipakai, nyala, ditanya } = dariPelajaran(pelajaran, penutup);
  const dicari = new Map();
  return Object.entries(bank).flatMap(([nama, b]) => {
    const beri = (masalah) => masalah.map((m) => `data/bank/${nama} ${m}`);
    if (b?.format !== FORMAT) return beri([`format ${b?.format} tidak dikenal, seharusnya ${FORMAT}`]);
    if (!pelajaran[`${b.id}.json`]) return beri([`pelajaran ${b.id} tidak ada`]);
    const c = new Konteks(r, b.id, { berTooltip: true });
    if (nama !== `${b.id}.json`) c.catat('id', 'nama berkas harus sama dengan id');
    try {
      c.bidang(b, 'bank', ['format', 'id', 'latihan']);
      if (c.daftar(b.latihan, 'latihan')) {
        b.latihan.forEach((l, i) => {
          const di = `latihan[${i}]`;
          if (!JENIS.includes(l?.jenis)) return c.catat(di, `jenis ${l?.jenis} belum boleh ada di bank`);
          periksaBabak(c, BERUJUKAN[l.jenis] ? tanpaRujukan(l) : l, di, LATIHAN);
          for (const { id } of l.soal) {
            if (!id?.startsWith('bank-')) c.catat(di, `id ${id} harus diawali bank-`);
            if (idDipakai.has(id)) c.catat(di, `id ${id} sudah dipakai di berkas lain`);
          }
          if (l.jenis === 'arti-ayat') periksaArtiAyat(c, l, di, nyala);
          if (l.jenis === 'cari-arti') periksaCari(c, l, di, dicari);
          if (BERUJUKAN[l.jenis]) periksaRujukan(c, l, di, ditanya);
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

/** Jumlah soal setiap pelajaran yang punya bank: dari pelajarannya, dari bank, dan yang arahnya dari arti ke kata Arab. */
export function hitung(bank, pelajaran, r) {
  const balik = ['pilih-arab', 'cari-arti'];
  return r.kurikulum.pelajaran
    .filter((p) => pelajaran[`${p.id}.json`] && bank[`${p.id}.json`])
    .map(({ id }) => {
      const jumlah = (b) => (b?.latihan ?? []).reduce((n, l) => n + l.soal.length, 0);
      return {
        id,
        pelajaran: jumlah(pelajaran[`${id}.json`]),
        bank: jumlah(bank[`${id}.json`]),
        balik: jumlah({ latihan: (bank[`${id}.json`]?.latihan ?? []).filter((l) => balik.includes(l.jenis)) }),
      };
    });
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  const r = bacaRujukan();
  const pelajaran = bacaFolder('data/pelajaran/');
  const bank = bacaFolder('data/bank/');
  const masalah = periksaBank(bank, pelajaran, bacaFolder('data/penutup/'), r);
  if (masalah.length) {
    console.error(masalah.join('\n'));
    console.error(`${masalah.length} masalah`);
    process.exit(1);
  }
  let total = 0;
  for (const h of hitung(bank, pelajaran, r)) {
    total += h.pelajaran + h.bank;
    console.log(`${h.id}: ${h.pelajaran} di pelajaran, ${h.bank} di bank (${h.balik} dari arti ke kata Arab), tersedia ${total}`);
  }
  console.log(`Lulus: ${Object.keys(bank).length} berkas bank soal.`);
}
