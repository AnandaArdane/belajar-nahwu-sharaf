// Pemeriksa latihan “Kenapa harakatnya begitu?”. Alasannya dicocokkan dengan hasil saringan alat/irab-isim.
import { BATAS, panjang } from './konteks.mjs';

// Harakat dan tanwinnya. Sama dengan `_namaHarakat` di lib/latihan/kenapa.dart.
const HARAKAT = { dhammah: '\u064F\u064C', fathah: '\u064E\u064B', kasrah: '\u0650\u064D' };
const SEMUA = new RegExp(`[${Object.values(HARAKAT).join('')}]`, 'gu');

const isiKata = (pola, kata) => String(pola).replaceAll('{kata}', kata);

/** Bagian yang ditandai harus berakhir di ujung isimnya, sebelum kata ganti yang menempel, dan hanya memuat harakat itu. */
function periksaTanda(c, w, k, irab, d) {
  const { bagian = [], tandai = [] } = w;
  if (tandai.length !== 1 || bagian[tandai[0]] === undefined) return c.catat(d, 'potong katanya, lalu tandai satu bagian yang memuat harakat akhirnya');
  let ujung = 0;
  for (const p of c.r.potongan.get(k.lokasi)) {
    ujung += p.teks.length;
    if (p.lokasi === irab.lokasi) break;
  }
  const nyala = bagian[tandai[0]];
  if (bagian.slice(0, tandai[0] + 1).join('').length !== ujung) c.catat(d, `${nyala} bukan akhir isimnya`);
  const harakat = nyala.match(SEMUA) ?? [];
  if (harakat.length !== 1) c.catat(d, `${nyala} harus memuat satu harakat, yaitu harakat akhirnya`);
  else if (!HARAKAT[irab.tanda].includes(harakat[0])) c.catat(d, `tandanya menurut data: ${irab.tanda}`);
}

export function kenapa(c, b, di) {
  c.bidang(b, di, ['jenis', 'judul', 'soal']);
  if (!String(b.judul).includes('{harakat}')) c.catat(`${di}.judul`, 'harus menyebut {harakat}');
  return (s, d) => {
    if (!c.bidang(s, d, ['id', 'kata', 'ayat', 'pilihan', 'jawab', 'petunjuk', 'alasan'])) return;
    c.teks(s.petunjuk, `${d}.petunjuk`, { isian: ['kata'] });
    c.teks(s.alasan, `${d}.alasan`, { isian: ['kata'] });
    const kata = c.kata(s.kata, `${d}.kata`);
    const ayat = c.ayat([s.ayat], `${d}.ayat`);
    if (!kata || !ayat.size) return;
    if (s.kata.lokasi === undefined || kata.length !== 1) return c.catat(d, 'harus satu kata dari ayat');
    const [k] = kata;
    if (!ayat.has(k.lokasi)) return c.catat(d, `${k.teks} tidak ada di potongan ayatnya`);
    const huruf = panjang(s.ayat.kata.join(' '));
    if (huruf > BATAS.kenapaAyat) c.catat(`${d}.ayat`, `${huruf} huruf, batasnya ${BATAS.kenapaAyat}. Pakai sebagian ayatnya`);
    for (const x of ['petunjuk', 'alasan']) {
      const n = panjang(isiKata(s[x], k.teks));
      if (n > BATAS.umpan) c.catat(`${d}.${x}`, `${n} huruf, batasnya ${BATAS.umpan}`);
    }

    const irab = c.r.irab.get(k.lokasi);
    if (!irab) return c.catat(d, `${k.teks} (${k.lokasi}) tidak lolos saringan i'rab, pakai kata lain`);
    periksaTanda(c, s.kata, k, irab, `${d}.kata`);
    // Kata yang menentukan i'rabnya, misalnya fi'il atau huruf jarnya, harus disebut supaya alasannya jelas.
    const sebab = [...(c.r.potongan.get(irab.pasangan.slice(0, irab.pasangan.lastIndexOf(':'))) ?? [])].find((p) => p.lokasi === irab.pasangan);
    if (sebab && !String(s.alasan).includes(sebab.teks)) c.catat(`${d}.alasan`, `harus menyebut ${sebab.teks}, kata yang menentukan i'rabnya`);

    if (!c.daftar(s.pilihan, `${d}.pilihan`, 3, 3) || !c.nomor(s.jawab, s.pilihan, d)) return;
    if (new Set(s.pilihan).size < 3) c.catat(d, 'ada pilihan yang sama');
    s.pilihan.forEach((p, i) => {
      const dp = `${d}.pilihan[${i}]`;
      if (!String(p).startsWith('kedudukan=')) return c.catat(dp, `${p} bukan kedudukan`);
      if (!c.syarat(p, dp)) return;
      const ya = c.uji(p, k, dp);
      if (ya !== (i === s.jawab)) c.catat(dp, `${k.teks} ${ya ? 'juga memenuhi' : 'tidak memenuhi'} ${p} menurut data`);
    });
  };
}
