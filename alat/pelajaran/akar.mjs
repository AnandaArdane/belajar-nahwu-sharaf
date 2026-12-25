// Pemeriksa latihan detektif akar. Hanya kata yang ketiga huruf akarnya tampak utuh yang diterima.
import { BATAS, panjang } from './konteks.mjs';

const PELAJARAN = '4.9'; // “Akar kata”

// Dua baris ubin di layar 390 × 844.
const HURUF_TERBANYAK = 8;

// و dan ي di akar sering berubah atau hilang (4.10), dan hamzah tampak sebagai أ, ؤ, atau ئ.
const BERUBAH = /[اويء]/;

// Asal katanya diperselisihkan, jadi kunci dari korpus hanya salah satu pendapat.
// Rujukan: Lisan al-‘Arab, di https://arabiclexicon.hawramani.com
const DILEWATI = {
  'شَيْطَٰن': 'ش ط ن atau ش ي ط',
  'مَلَك': 'م ل ك, ل ء ك, atau ء ل ك',
  'مَدِينَة': 'م د ن atau د ي ن',
};

/** Huruf satu kata tanpa harakat, seperti di ubinnya. Alif kecil tidak ikut, ٱ menjadi ا. */
export const hurufKata = (teks) => [...teks.replace(/[\p{M}\u0640\u06E5\u06E6]/gu, '').replaceAll('\u0671', 'ا')];

/** Alasan kata ini tidak boleh menjadi soal akar, atau null kalau boleh. */
export function tolakAkar(k, r) {
  const inti = r.potongan.get(k.lokasi).filter((p) => p.peran === 'inti');
  if (k.jenis === 'huruf' || k.akar === '-' || k.akar === '?' || inti.length > 1) return 'tidak punya satu akar yang jelas di data';
  const akar = k.akar.split(' ');
  if (akar.length !== 3) return `akarnya ${akar.length} huruf (${k.akar})`;
  const [{ kelas, lema }] = inti;
  if (Object.hasOwn(DILEWATI, lema)) return `asal katanya diperselisihkan: ${DILEWATI[lema]}`;
  if (kelas === 'PN') return 'nama, jadi akarnya tidak dijadikan soal';
  if (BERUBAH.test(k.akar)) return `akar ${k.akar} memuat huruf yang bisa berubah`;
  if (/[\u0654\u0655]/.test(k.teks)) return 'hamzahnya di atas garis sambung, jadi hurufnya tidak lengkap di ubin';
  const huruf = hurufKata(k.teks);
  let cocok = 0;
  for (const h of huruf) if (h === akar[cocok]) cocok++;
  if (cocok < 3) return `huruf akar ${k.akar} tidak tampak semuanya`;
  if (huruf.length < 4) return 'tidak punya huruf tambahan';
  if (huruf.length > HURUF_TERBANYAK) return `${huruf.length} huruf, batasnya ${HURUF_TERBANYAK}`;
  return null;
}

export function akar(c, b, di) {
  c.bidang(b, di, ['jenis', 'judul', 'petunjuk', 'penjelasan', 'soal']);
  if (!c.sudah(PELAJARAN)) c.catat(di, `akar kata baru diajarkan di ${PELAJARAN}`);
  c.teks(b.petunjuk, `${di}.petunjuk`, { maks: BATAS.umpan });
  c.teks(b.penjelasan, `${di}.penjelasan`, { isian: ['akar', 'seakar'] });
  if (!String(b.penjelasan).includes('{akar}')) c.catat(`${di}.penjelasan`, 'harus menyebut {akar}');
  return (s, d) => {
    if (!c.bidang(s, d, ['id', 'kata', 'huruf', 'akar', 'seakar'])) return;
    // Bagian dan warna akan membocorkan jawabannya.
    if (s.kata?.lokasi === undefined || s.kata.bagian || s.kata.tandai) return c.catat(d, 'kata hanya berisi lokasi dan teks');
    const kata = c.kata(s.kata, `${d}.kata`);
    if (!kata) return;
    if (kata.length !== 1) return c.catat(d, 'harus satu kata dari ayat');
    const [k] = kata;
    const tolak = tolakAkar(k, c.r);
    if (tolak) return c.catat(d, `${k.teks} tidak bisa dipakai: ${tolak}`);
    const huruf = hurufKata(k.teks);
    if (JSON.stringify(s.huruf) !== JSON.stringify(huruf)) c.catat(d, `hurufnya menurut data: ${JSON.stringify(huruf)}`);
    if (s.akar !== k.akar) c.catat(d, `akarnya menurut data: ${k.akar}`);
    const seakar = c.r.seakar.get(k.akar);
    if (s.seakar !== seakar) c.catat(d, `kata seakar menurut data: ${seakar}`);
    const n = panjang(String(b.penjelasan).replace('{akar}', k.akar).replace('{seakar}', seakar));
    if (n > BATAS.umpan) c.catat(d, `penjelasannya ${n} huruf, batasnya ${BATAS.umpan}`);
  };
}
