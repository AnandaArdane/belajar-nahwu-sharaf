// Pemeriksa latihan bedah ayat. Kedudukan, tanda, dan 'amilnya dicocokkan dengan hasil saringan alat/irab-isim.
import { BATAS, panjang } from './konteks.mjs';

const lokasiKata = (potongan) => potongan.slice(0, potongan.lastIndexOf(':'));

/** Potongan kata yang ditampilkan: bagian yang ditandai, atau seluruh katanya. */
const tampil = (w) => (w.tandai ? w.tandai.map((i) => w.bagian?.[i]).join('') : w.teks);

/** Kata Arab bantuan harus dari ayat, karena dicocokkan dengan datanya. */
function kataAyat(c, w, d) {
  const kata = c.kata(w, d);
  if (kata && !kata.length) c.catat(d, 'harus kata dari ayat');
  return kata?.length ? kata : null;
}

function periksaKata(c, k, ayat, pilihan, d) {
  if (!c.bidang(k, d, ['lokasi', 'jawab', 'irab', 'tanda', 'jenis', 'amil', 'mirip', 'keliru', 'alasan'])) return;
  c.teks(k.jenis, `${d}.jenis`, { maks: BATAS.bantuan });
  c.teks(k.alasan, `${d}.alasan`, { maks: BATAS.umpan });
  const kata = ayat.get(k.lokasi);
  if (!kata) return c.catat(d, `${k.lokasi} tidak ada di ayatnya`);

  const irab = c.r.irab.get(k.lokasi);
  if (!irab) return c.catat(d, `${kata.teks} (${k.lokasi}) tidak lolos saringan i'rab, pakai kata lain`);
  for (const x of ['irab', 'tanda']) if (k[x] !== irab[x]) c.catat(`${d}.${x}`, `menurut data: ${irab[x]}`);
  // Semua yang lolos saringan i'rab isim adalah isim.
  if (!String(k.jenis).startsWith('Isim')) c.catat(`${d}.jenis`, `${kata.teks} isim`);
  if (/ال/.test(k.jenis) && !kata.teks.startsWith('ٱل')) c.catat(`${d}.jenis`, `${kata.teks} tidak diawali ال`);

  if (!c.nomor(k.jawab, pilihan, d)) return;
  pilihan.forEach((p, i) => {
    if (!c.r.syarat.syarat[p?.syarat]) return;
    const ya = c.uji(p.syarat, kata, d);
    if (ya !== (i === k.jawab)) c.catat(d, `${kata.teks} ${ya ? 'juga memenuhi' : 'tidak memenuhi'} ${p.syarat} menurut data`);
  });
  const nomor = pilihan.map((_, i) => String(i)).filter((i) => i !== String(k.jawab));
  if (c.bidang(k.keliru, `${d}.keliru`, nomor)) for (const i of nomor) c.teks(k.keliru[i], `${d}.keliru.${i}`, { maks: BATAS.umpan });

  if (c.bidang(k.amil, `${d}.amil`, ['nama', 'teks', 'kata'])) {
    c.teks(k.amil.nama, `${d}.amil.nama`, { maks: BATAS.bantuan });
    c.teks(k.amil.teks, `${d}.amil.teks`, { maks: BATAS.bantuan });
    const amil = kataAyat(c, k.amil.kata, `${d}.amil.kata`);
    const potongan = [...(c.r.potongan.get(lokasiKata(irab.pasangan)) ?? [])].find((p) => p.lokasi === irab.pasangan);
    if (amil && (amil.length !== 1 || amil[0].lokasi !== lokasiKata(irab.pasangan) || tampil(k.amil.kata) !== potongan?.teks)) {
      c.catat(`${d}.amil.kata`, `'amilnya menurut data: ${potongan?.teks} (${irab.pasangan})`);
    }
    const huruf = potongan?.jenis === 'huruf';
    if (huruf !== /huruf/i.test(k.amil.nama) || huruf !== /huruf/i.test(k.amil.teks)) c.catat(`${d}.amil`, `'amilnya ${huruf ? 'huruf' : 'bukan huruf'} menurut data`);
  }

  if (c.bidang(k.mirip, `${d}.mirip`, ['teks', 'kata'])) {
    c.teks(k.mirip.teks, `${d}.mirip.teks`, { maks: BATAS.bantuan });
    const mirip = kataAyat(c, k.mirip.kata, `${d}.mirip.kata`);
    if (!mirip) return;
    const akhir = mirip.at(-1);
    if (ayat.has(akhir.lokasi)) c.catat(`${d}.mirip`, 'contohnya harus dari ayat lain');
    const sama = c.r.irab.get(akhir.lokasi)?.kedudukan;
    if (sama !== irab.kedudukan) c.catat(`${d}.mirip`, `${akhir.teks} (${akhir.lokasi}) ${sama ?? 'tidak lolos saringan'}, sedangkan ${kata.teks} ${irab.kedudukan}`);
    const sebut = /^Ayat (\d+):/.exec(k.mirip.teks)?.[1];
    if (sebut && !akhir.lokasi.startsWith(`${k.lokasi.split(':')[0]}:${sebut}:`)) c.catat(`${d}.mirip.teks`, `contohnya di ${akhir.lokasi}, bukan ayat ${sebut}`);
  }
}

export function bedah(c, b, di) {
  c.bidang(b, di, ['jenis', 'judul', 'pilihan', 'soal']);
  const pilihan = Array.isArray(b.pilihan) ? b.pilihan : [];
  c.daftar(b.pilihan, `${di}.pilihan`, 3, 3);
  pilihan.forEach((p, i) => {
    const d = `${di}.pilihan[${i}]`;
    if (!c.bidang(p, d, ['syarat', 'teks'])) return;
    c.teks(p.teks, `${d}.teks`, { maks: BATAS.pilihan });
    if (!String(p.syarat).startsWith('kedudukan=')) return c.catat(d, `${p.syarat} bukan kedudukan`);
    if (!c.syarat(p.syarat, d)) return;
    // Di layar, katanya saja yang dibaca, jadi harus sama dengan kedudukan yang diperiksa.
    if (p.teks.toLowerCase().replace(/[^a-z]/g, '') !== p.syarat.slice('kedudukan='.length).replace(/[^a-z]/g, '')) c.catat(d, `${p.teks} bukan nama ${p.syarat}`);
  });
  if (new Set(pilihan.map((p) => p?.syarat)).size < pilihan.length) c.catat(`${di}.pilihan`, 'ada pilihan yang sama');
  return (s, d) => {
    if (!c.bidang(s, d, ['id', 'ayat', 'arti', 'kata', 'lain', 'rujukan'])) return;
    const ayat = c.ayat([s.ayat], `${d}.ayat`);
    if (!ayat.size || !c.daftar(s.kata, `${d}.kata`)) return;
    const huruf = panjang(s.ayat.kata.join(' '));
    if (huruf > BATAS.kenapaAyat) c.catat(`${d}.ayat`, `${huruf} huruf, batasnya ${BATAS.kenapaAyat}. Pakai sebagian ayatnya`);
    c.artiSoal(s.arti, ayat, `${d}.arti`);
    s.kata.forEach((k, i) => periksaKata(c, k, ayat, pilihan, `${d}.kata[${i}]`));

    // Setiap kata ditanyakan, atau disebut kedudukannya di hasil.
    const ditanya = s.kata.map((k) => k?.lokasi);
    if (new Set(ditanya).size < ditanya.length) c.catat(`${d}.kata`, 'ada kata yang ditanyakan dua kali');
    const sisa = [...ayat.values()].filter((k) => !ditanya.includes(k.lokasi));
    if (c.bidang(s.lain, `${d}.lain`, sisa.map((k) => k.lokasi))) {
      for (const k of sisa) {
        c.teks(s.lain[k.lokasi], `${d}.lain.${k.lokasi}`, { maks: BATAS.bantuan });
        if ((k.jenis === 'huruf') !== /huruf/i.test(s.lain[k.lokasi])) c.catat(`${d}.lain.${k.lokasi}`, `${k.teks} ${k.jenis} menurut data`);
      }
    }
    if (c.daftar(s.rujukan, `${d}.rujukan`)) {
      for (const r of s.rujukan) if (!/https:\/\/\S+$/.test(r)) c.catat(`${d}.rujukan`, 'setiap rujukan menyebut kitabnya dan berakhir dengan tautannya');
    }
  };
}
