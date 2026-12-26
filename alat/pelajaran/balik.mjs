// Dua jenis soal yang arahnya dari arti ke kata Arab: memilih katanya (`pilih-arab`), dan
// mencarinya di ayat (`cari-arti`). Aturannya dijelaskan di data/bank/README.md.
import { memuatArti, memuatKata } from '../kosakata/periksa.mjs';
import { kataDi, kerangka } from './rujukan.mjs';

/** Terjemahan terpanjang yang ditampilkan, supaya jawabannya tetap terlihat tanpa menggulir jauh. */
export const BATAS_TERJEMAHAN = 160;

/** Arti ayat tanpa nomor catatan kaki, dan tanpa spasi yang ditinggalkannya. */
export const terjemahan = (ayat, r) => r.arti[ayat]?.arti.replace(/\s*\[\d+\]/g, '').replace(/\s+([.,])/g, '$1');

const semuaArti = (k) => k.arti.map((a) => a.arti);
const memuat = (a, b) => ` ${a} `.toLowerCase().includes(` ${b} `.toLowerCase());

// Artinya ditulis berbeda, tetapi di ayat lain katanya bisa saling menggantikan.
const BERDEKATAN = [['li', 'ila'], ['bi', 'fi']];

/** Dua kosakata yang tidak boleh menjadi pengecoh satu sama lain. */
export const mirip = (a, b) =>
  BERDEKATAN.some((p) => p.includes(a.id) && p.includes(b.id)) ||
  semuaArti(a).some((x) => semuaArti(b).some((y) => memuat(x, y) || memuat(y, x)));

const AWALAN = { وَ: 'wa', بِ: 'bi', لِ: 'li' };
const bertasydid = (s) => /\u0651/.test(s.normalize('NFD').match(/\P{M}\p{M}*$/u)?.[0] ?? '');

/** Apakah `teks` tepat kata `ar`, dan hanya harakat akhirnya yang boleh berbeda. */
function tepat(kata, ar) {
  // Alif sesudah fathatain, seperti di كِتَـٰبًا, bukan bagian katanya.
  const teks = kata.replace(/\u064B\u0627$/, '\u064B');
  return kerangka(teks) === kerangka(ar) && memuatKata(teks, ar) && bertasydid(teks) === bertasydid(ar);
}

/**
 * Kosakata yang menyusun satu kata di ayat, dan artinya di sana. Awalan وَ, بِـ, dan لِـ ikut diartikan.
 * null kalau katanya tidak ada di kosakata. `teks` kosong kalau artinya tidak bisa dipastikan.
 */
export function kenali(k, arti, r) {
  const potongan = [...r.potongan.get(k.lokasi)];
  const dari = [];
  while (potongan.length > 1 && potongan[0].peran === 'awalan' && potongan[0].kelas !== 'DET') {
    const id = AWALAN[potongan.shift().teks];
    if (!id) return null;
    dari.push(id);
  }
  const utuh = potongan.map((p) => p.teks).join('');
  const inti = potongan.filter((p) => p.kelas !== 'DET').map((p) => p.teks).join('');
  const kata = [...r.kosakata.values()].find((x) => tepat(utuh, x.ar) || tepat(inti, x.ar));
  if (!kata) return null;
  dari.push(kata.id);
  const pilih = (daftar) => daftar.find((a) => memuatArti(arti, a));
  let teks = pilih(semuaArti(kata)) ?? kata.arti[0].arti;
  for (const id of dari.slice(0, -1).reverse()) {
    const awal = semuaArti(r.kosakata.get(id));
    teks = id === 'wa' ? `dan ${teks}` : pilih(awal.map((a) => `${a} ${teks}`));
    if (!teks) break;
  }
  return { dari, teks };
}

// Huruf yang artinya berdekatan dengan kata yang dicari, walaupun belum diajarkan: عَلَىٰ dan عَن.
const HURUF_BERDEKATAN = { ila: /^[وف]?عل[ىي]/u, min: /^[وف]?عن(?:ه|ها|هم|ك|كم|ا)?$/u };

/** Alasan kata `cari` bukan satu-satunya jawaban untuk `arti` di ayatnya. null kalau soalnya jelas. */
export function tolakCari({ ayat, cari, kosakata, arti }, r) {
  const k = r.kosakata.get(kosakata);
  const kata = kataDi(ayat, r);
  const teks = terjemahan(ayat, r);
  const dicari = kata?.find((x) => x.lokasi === cari);
  if (!k || !dicari || !teks) return 'katanya, ayatnya, atau artinya tidak ada';
  if (kata.length > 10) return `${kata.length} kata, batasnya 10`;
  if (teks.length > BATAS_TERJEMAHAN) return `terjemahannya ${teks.length} huruf, batasnya ${BATAS_TERJEMAHAN}`;
  const dikenal = kenali(dicari, teks, r);
  if (dikenal?.dari.join() !== kosakata) return `${dicari.teks} bukan ${k.ar} yang berdiri sendiri`;
  if (!semuaArti(k).includes(arti)) return `“${arti}” bukan arti ${k.ar}`;
  if (pecahArti(teks, arti).length !== 3) return `“${arti}” tidak tertulis tepat sekali di terjemahan ${ayat}`;
  for (const x of kata) {
    if (x === dicari) continue;
    const lain = kenali(x, teks, r);
    if (lain && !lain.teks) return `arti ${x.teks} di ayat ini tidak bisa dipastikan`;
    if (lain?.dari.some((id) => mirip(k, r.kosakata.get(id)))) return `${x.teks} artinya sama atau mirip`;
    if ([...r.kosakata.values()].some((y) => semuaArti(y).some((a) => semuaArti(k).includes(a)) && kerangka(x.teks).includes(kerangka(y.ar)))) {
      return `${x.teks} memuat kata yang seartinya`;
    }
    // Kata seakar yang belum diajarkan bisa terbaca sama artinya, misalnya قَالَ dan أَقُولُ.
    if (!lain && x.akar === dicari.akar && /\p{L}/u.test(x.akar)) return `${x.teks} seakar dengan ${dicari.teks}`;
    if (HURUF_BERDEKATAN[kosakata]?.test(kerangka(x.teks))) return `arti ${x.teks} berdekatan`;
  }
  return null;
}

/** Memecah terjemahan di setiap `arti` yang berdiri sebagai kata: [sebelum, arti, sesudah, …]. */
export const pecahArti = (teks, arti) =>
  teks.split(new RegExp(`(?<![\\p{L}\\p{M}-])(${arti.replace(/[.*+?^\${}()|[\]\\]/g, '\\$&')})(?![\\p{L}\\p{M}-])`, 'iu'));

/** Kata lain di ayat yang ada di kosakata, untuk penjelasan kalau salah satunya yang diketuk. */
export const kenalDi = ({ ayat, cari }, r) =>
  Object.fromEntries(
    kataDi(ayat, r)
      .filter((x) => x.lokasi !== cari)
      .map((x) => [x.lokasi, kenali(x, terjemahan(ayat, r), r)])
      .filter(([, v]) => v),
  );
