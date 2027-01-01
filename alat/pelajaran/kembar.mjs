// Pemeriksa latihan “Kembar beda”: dua kata yang hanya berbeda di hal yang ditanyakan.
import { BATAS, panjang } from './konteks.mjs';

// Yang boleh berbeda untuk setiap kunci syarat. Syarat lain belum bisa diperiksa. I'rab fi'il ikut boleh berbeda,
// supaya يَخْلُقُ bisa dipasangkan dengan يُخْلَقْ.
const BEDA = { bina: ['bina', 'irab'] };

/** Semua yang harus sama: akar, bentuk selain yang ditanyakan, dan yang menempel. */
function sidik(k, r, beda) {
  const bentuk = k.bentuk.split(';').filter((b) => !beda.includes(b.split('=')[0]));
  const tempel = r.potongan.get(k.lokasi).filter((p) => p.peran !== 'inti').map((p) => `${p.peran}:${p.teks}`);
  return JSON.stringify([k.jenis, k.akar, bentuk, tempel]);
}

export function kembar(c, b, di) {
  c.bidang(b, di, ['jenis', 'judul', 'syarat', 'soal']);
  if (!String(b.judul).includes('{syarat}')) c.catat(`${di}.judul`, 'harus menyebut {syarat}');
  const beda = BEDA[String(b.syarat).split('=')[0]];
  if (!beda) c.catat(di, `syarat ${b.syarat} belum bisa dipakai di kembar`);
  const syarat = beda && c.syarat(b.syarat, di) ? b.syarat : null;
  const jawab = Array.isArray(b.soal) ? b.soal.map((s) => s?.jawab) : [];
  if (jawab.length > 2 && new Set(jawab).size === 1) c.catat(di, 'jawabannya selalu di tempat yang sama');
  return (s, d) => {
    if (!c.bidang(s, d, ['id', 'pilihan', 'jawab', 'petunjuk', 'alasan'])) return;
    for (const x of ['petunjuk', 'alasan']) c.teks(s[x], `${d}.${x}`, { isian: ['kata', 'lain'] });
    if (!c.daftar(s.pilihan, `${d}.pilihan`, 2, 2) || !c.nomor(s.jawab, s.pilihan, d)) return;
    const kata = s.pilihan.map((p, i) => c.kata(p, `${d}.pilihan[${i}]`));
    if (kata.includes(null)) return;
    if (kata.some((k) => k.length !== 1)) return c.catat(d, 'setiap pilihan harus satu kata dari ayat');
    const isian = { kata: s.pilihan[s.jawab].teks, lain: s.pilihan[1 - s.jawab].teks };
    for (const x of ['petunjuk', 'alasan']) {
      const n = panjang(String(s[x]).replace(/\{(\w+)\}/g, (_, k) => isian[k] ?? ''));
      if (n > BATAS.umpan) c.catat(`${d}.${x}`, `${n} huruf, batasnya ${BATAS.umpan}`);
    }
    if (!syarat) return;
    const [k1, k2] = kata.flat();
    if (sidik(k1, c.r, beda) !== sidik(k2, c.r, beda)) c.catat(d, `${k1.teks} dan ${k2.teks} berbeda di hal lain: akar, bentuk, atau tempelannya`);
    [k1, k2].forEach((k, i) => {
      const dp = `${d}.pilihan[${i}]`;
      const ya = c.uji(syarat, k, dp);
      if (ya !== null && ya !== (i === s.jawab)) c.catat(dp, `${k.teks} ${ya ? 'juga memenuhi' : 'tidak memenuhi'} ${syarat} menurut data`);
    });
  };
}
