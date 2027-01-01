// Semua jenis cek paham dan latihan. Jenis baru didaftarkan di CEK atau LATIHAN,
// dan pelajaran memakainya lewat bidang `jenis`.
import { akar } from './akar.mjs';
import { kenalDi, mirip, terjemahan, tolakCari } from './balik.mjs';
import { bolehFrasa, hurufBertugas, kataDi, kerangka, penuhi, tempelan } from './rujukan.mjs';
import { BATAS, panjang } from './konteks.mjs';
import { kembar } from './kembar.mjs';
import { kenapa } from './kenapa.mjs';
import { bacaBentuk, pecahBentuk, tolakTashrif, tulisanPelaku } from './tashrif.mjs';

const isi = (pola, nilai) => (pola ?? '').replace(/\{(\w+)\}/g, (_, k) => nilai[k] ?? '');

/** Penjelasan yang muncul setelah dijawab, dengan semua isiannya, harus muat. */
function muat(c, di, kalimat, maks) {
  const n = panjang(kalimat.filter(Boolean).join(' '));
  if (n > maks) c.catat(di, `penjelasannya ${n} huruf, batasnya ${maks}`);
}

function pilihKata(c, b, di) {
  c.bidang(b, di, ['jenis', 'tanya', 'benar', 'salah', 'lulus', 'soal'], ['syarat', 'rujukan']);
  c.teks(b.benar, `${di}.benar`, { isian: ['kunci'] });
  c.teks(b.salah, `${di}.salah`, { isian: ['pilihan'] });
  // Kunci dari data lewat `syarat`, atau dipilih sendiri dengan `rujukan`.
  if ((b.syarat === undefined) === (b.rujukan === undefined)) c.catat(di, 'isi salah satu: syarat atau rujukan');
  else if (b.rujukan !== undefined && !String(b.rujukan).trim()) c.catat(di, 'rujukan kosong');
  const syarat = b.syarat !== undefined && c.syarat(b.syarat, di) ? b.syarat : null;
  return (s, d) => {
    if (!c.bidang(s, d, ['id', 'pilihan', 'jawab'], ['alasan']) || !c.daftar(s.pilihan, `${d}.pilihan`, 4, 4)) return;
    if (!c.nomor(s.jawab, s.pilihan, d)) return;
    if (s.alasan !== undefined) c.teks(s.alasan, `${d}.alasan`);
    if (new Set(s.pilihan.map((p) => p?.teks)).size < 4) c.catat(d, 'ada pilihan yang sama');
    s.pilihan.forEach((p, i) => {
      const dp = `${d}.pilihan[${i}]`;
      const kata = c.kata(p, dp, { boleh: ['alasan'] });
      if (p?.alasan !== undefined) c.teks(p.alasan, `${dp}.alasan`);
      if (!kata) return;
      // Gabungan dua kata, misalnya benda dan sifatnya, hanya bisa dicocokkan dengan syarat yang melihat keduanya.
      const satu = syarat && !bolehFrasa(syarat);
      if (kata.length > (satu ? 1 : 2)) return c.catat(dp, satu ? 'harus satu kata dari ayat' : 'paling banyak dua kata dari ayat');
      if (syarat) {
        const ya = c.ujiPilihan(syarat, kata, dp);
        if (ya !== null && ya !== (i === s.jawab)) {
          c.catat(dp, `${p.teks} ${ya ? 'juga memenuhi' : 'tidak memenuhi'} ${syarat} menurut data`);
        }
      }
      const benar = [isi(b.benar, { kunci: s.pilihan[s.jawab].teks }), s.alasan];
      muat(c, dp, i === s.jawab ? benar : [p.alasan ?? isi(b.salah, { pilihan: p.teks }), ...benar], BATAS.umpan);
    });
  };
}

/** Pilihan arti: id kosakata, atau { teks } untuk gabungan kata dan pengecoh khusus. */
function pilihanArti(c, p, d) {
  if (typeof p === 'string') {
    const k = c.kosakata(p, d);
    return k && { id: p, teks: k.arti[0].arti, semua: k.arti.map((a) => a.arti), ar: k.ar };
  }
  if (!c.bidang(p, d, ['teks'], ['dari', 'alasan', 'kutipan'])) return null;
  c.teks(p.teks, `${d}.teks`);
  if (p.dari === undefined && p.alasan === undefined) c.catat(d, 'isi dari (kosakata penyusunnya) atau alasan');
  if (p.alasan !== undefined) c.teks(p.alasan, `${d}.alasan`);
  const dari = p.dari !== undefined && c.daftar(p.dari, `${d}.dari`) ? p.dari.map((id) => c.kosakata(id, d)) : [];
  return { teks: p.teks, semua: [p.teks], alasan: p.alasan, kutipan: p.kutipan, dari: dari.filter(Boolean) };
}

function semuaPilihanArti(c, s, d) {
  if (!c.daftar(s.pilihan, `${d}.pilihan`, 4, 4) || !c.nomor(s.jawab, s.pilihan, d)) return null;
  const pilihan = s.pilihan.map((p, i) => pilihanArti(c, p, `${d}.pilihan[${i}]`));
  if (pilihan.some((p) => !p)) return null;
  const kunci = pilihan[s.jawab];
  pilihan.forEach((p, i) => {
    const dp = `${d}.pilihan[${i}]`;
    if (panjang(p.teks) > BATAS.pilihan) c.catat(dp, `${panjang(p.teks)} huruf, batasnya ${BATAS.pilihan}`);
    if (p !== kunci && p.semua.some((a) => kunci.semua.includes(a))) c.catat(dp, `“${p.teks}” juga arti yang benar`);
    if (pilihan.findIndex((x) => x.teks === p.teks) !== i) c.catat(dp, `pilihan “${p.teks}” ada dua`);
  });
  return pilihan;
}

function pilihArti(c, b, di) {
  c.bidang(b, di, ['jenis', 'tanya', 'benar', 'salah', 'lulus', 'soal']);
  c.teks(b.benar, `${di}.benar`, { isian: ['kata', 'kunci'] });
  c.teks(b.salah, `${di}.salah`, { isian: ['pilihan', 'katanya'] });
  return (s, d) => {
    if (!c.bidang(s, d, ['id', 'kata', 'pilihan', 'jawab', 'alasan'])) return;
    const kata = c.kosakata(s.kata, d);
    c.teks(s.alasan, `${d}.alasan`);
    const pilihan = semuaPilihanArti(c, s, d);
    if (!kata || !pilihan) return;
    c.surah(kata.arti[0].lokasi, d);
    if (pilihan[s.jawab].id !== s.kata) c.catat(d, `jawabannya bukan arti ${s.kata}`);
    pilihan.forEach((p, i) => {
      // Pengecoh tanpa kosakata tidak punya {katanya}, jadi penjelasannya wajib ditulis.
      if (!p.id && !p.alasan) c.catat(`${d}.pilihan[${i}]`, 'alasan belum diisi');
      const benar = isi(b.benar, { kata: kata.ar, kunci: pilihan[s.jawab].teks });
      const lanjut = i === s.jawab ? s.alasan : (p.alasan ?? isi(b.salah, { pilihan: p.teks, katanya: p.ar }));
      muat(c, `${d}.pilihan[${i}]`, [benar, lanjut], BATAS.umpan);
    });
  };
}

function artiAyat(c, b, di) {
  c.bidang(b, di, ['jenis', 'judul', 'benar', 'ayat', 'soal']);
  c.teks(b.benar, `${di}.benar`, { isian: ['kata', 'kunci'] });
  const ayat = c.ayat(b.ayat, `${di}.ayat`);
  // Aplikasi memakai potongan pertama dari ayat itu, jadi katanya harus ada di sana.
  const pertama = (nomor) => kataDi(b.ayat.find((a) => a.lokasi === nomor || a.lokasi.startsWith(`${nomor}:`))?.lokasi, c.r) ?? [];
  return (s, d) => {
    if (!c.bidang(s, d, ['id', 'nyala', 'pilihan', 'jawab', 'alasan'])) return;
    c.teks(s.alasan, `${d}.alasan`);
    const [, awalan, awal, akhir = awal] = /^(\d+:\d+):(\d+)(?:-(\d+))?$/.exec(s.nyala) ?? [];
    const kata = [];
    for (let i = Number(awal); i <= Number(akhir); i++) kata.push(ayat.get(`${awalan}:${i}`));
    if (!kata.length || kata.includes(undefined)) return c.catat(d, `nyala ${s.nyala} tidak ada di ayatnya`);
    if (!kata.every((k) => pertama(awalan).includes(k))) return c.catat(d, `nyala ${s.nyala} tidak ada di potongan pertama ayatnya`);
    const pilihan = semuaPilihanArti(c, s, d);
    if (!pilihan) return;
    // Kunci harus tersusun dari kata yang menyala. Gabungan kata juga dikutip dari terjemahannya.
    const kunci = pilihan[s.jawab];
    const teks = kata.map((k) => k.teks).join(' ');
    for (const k of kunci.id ? [kunci] : kunci.dari) {
      if (!kerangka(teks).includes(kerangka(k.ar))) c.catat(d, `${k.ar} tidak ada di ${teks}`);
    }
    if (!kunci.id && !kunci.dari.length) c.catat(d, 'kunci harus berasal dari kosakata');
    if (!kunci.id && !(kunci.kutipan && c.r.arti[awalan].arti.includes(kunci.kutipan))) {
      c.catat(d, `kutipan “${kunci.kutipan ?? ''}” tidak ada di arti ${awalan}`);
    }
    muat(c, d, [isi(b.benar, { kata: teks, kunci: kunci.teks }), s.alasan], BATAS.umpanBeruntun);
  };
}

function pasangArti(c, b, di) {
  c.bidang(b, di, ['jenis', 'judul', 'soal']);
  return (s, d) => {
    if (!c.bidang(s, d, ['id', 'arti', 'kata', 'ingat'])) return;
    if (!c.daftar(s.arti, `${d}.arti`, 5, 5) || !c.daftar(s.kata, `${d}.kata`, 5, 5)) return;
    const urut = (x) => JSON.stringify([...x].sort());
    if (new Set(s.arti).size < 5 || urut(s.arti) !== urut(s.kata)) c.catat(d, 'kedua kolom harus berisi lima kata yang sama');
    if (urut(Object.keys(s.ingat)) !== urut(s.arti)) c.catat(d, 'ingat harus ada untuk kelima kata');
    const artinya = new Set();
    for (const id of s.arti) {
      const k = c.kosakata(id, d);
      if (!k) continue;
      if (/\s/.test(k.ar)) c.catat(d, `${k.ar} lebih dari satu kata`);
      for (const { arti } of k.arti) {
        if (artinya.has(arti)) c.catat(d, `arti “${arti}” dipakai dua kata`);
        artinya.add(arti);
      }
      if (s.ingat[id] === undefined) continue;
      c.teks(s.ingat[id], `${d}.ingat.${id}`);
      muat(c, `${d}.ingat.${id}`, [`${k.ar} berarti ${k.arti[0].arti}.`, s.ingat[id]], BATAS.umpan);
    }
  };
}

function pilihArab(c, b, di) {
  c.bidang(b, di, ['jenis', 'judul', 'benar', 'salah', 'soal']);
  c.teks(b.benar, `${di}.benar`, { isian: ['kata', 'arti', 'letak'] });
  c.teks(b.salah, `${di}.salah`, { isian: ['pilihan', 'artinya'] });
  return (s, d) => {
    if (!c.bidang(s, d, ['id', 'arti', 'pilihan', 'jawab'])) return;
    if (!c.daftar(s.pilihan, `${d}.pilihan`, 4, 4) || !c.nomor(s.jawab, s.pilihan, d)) return;
    const pilihan = s.pilihan.map((id, i) => c.kosakata(id, `${d}.pilihan[${i}]`));
    if (pilihan.includes(null)) return;
    const kunci = pilihan[s.jawab];
    const dipakai = kunci.arti.find((a) => a.arti === s.arti);
    if (!dipakai) return c.catat(d, `“${s.arti}” bukan arti ${kunci.ar}`);
    c.surah(dipakai.lokasi, d);
    if (panjang(s.arti) > BATAS.pilihan) c.catat(d, `artinya ${panjang(s.arti)} huruf, batasnya ${BATAS.pilihan}`);
    pilihan.forEach((p, i) => {
      const dp = `${d}.pilihan[${i}]`;
      if (/\s/.test(p.ar)) c.catat(dp, `${p.ar} lebih dari satu kata`);
      if (i === s.jawab) return;
      if (mirip(p, kunci)) c.catat(dp, `arti ${p.ar} sama atau mirip dengan ${kunci.ar}`);
      if (s.pilihan.indexOf(s.pilihan[i]) !== i) c.catat(dp, `pilihan ${p.ar} ada dua`);
    });
  };
}

function cariArti(c, b, di) {
  c.bidang(b, di, ['jenis', 'judul', 'benar', 'salah', 'belum', 'soal']);
  c.teks(b.benar, `${di}.benar`, { isian: ['kata', 'arti'] });
  c.teks(b.salah, `${di}.salah`, { isian: ['pilihan', 'artinya'] });
  c.teks(b.belum, `${di}.belum`, { isian: ['pilihan'] });
  return (s, d) => {
    if (!c.bidang(s, d, ['id', 'ayat', 'cari', 'kosakata', 'arti', 'terjemahan', 'kenal'])) return;
    const kata = c.ayat([s.ayat], `${d}.ayat`);
    if (!kata.size || !c.kosakata(s.kosakata, d)) return;
    const { lokasi: ayat } = s.ayat;
    if (ayat.split(':').length !== 2) return c.catat(d, 'ayatnya harus utuh, karena terjemahannya juga utuh');
    if (!kata.has(s.cari)) return c.catat(d, `cari ${s.cari} tidak ada di ayatnya`);
    const soal = { ...s, ayat };
    const tolak = tolakCari(soal, c.r);
    if (tolak) return c.catat(d, tolak);
    const judul = panjang(isi(b.judul, s));
    if (judul > BATAS.judul) c.catat(d, `judul dengan artinya ${judul} huruf, batasnya ${BATAS.judul}`);
    if (s.terjemahan !== terjemahan(ayat, c.r)) c.catat(d, `terjemahan ${ayat} tidak sama dengan data`);
    const kenal = kenalDi(soal, c.r);
    if (JSON.stringify(s.kenal) !== JSON.stringify(kenal)) c.catat(d, `kenal menurut data: ${JSON.stringify(kenal)}`);
  };
}

const syaratLatihan = (c, b, di) => (c.daftar(b.syarat, `${di}.syarat`) ? b.syarat.filter((s) => c.syarat(s, di)) : []);

// Bagian yang boleh ditunjuk sebagai tandanya. Syarat lain belum bisa diketuk.
const LETAK = {
  al: (kata) => /[\u0671ل]\p{M}*ل/u.test(kata.teks),
  tanwin: (kata) => /[\u064B-\u064D]/.test(kata.teks),
  // Huruf yang menempel harus dipotong tepat di batasnya.
  'huruf=jar': ({ isi }) => isi?.length === 1 && hurufBertugas('jar', isi[0]) === true,
  // Semua huruf di depan, atau semua kata ganti di belakang, menjadi satu bagian: فَسَ|يَكْفِي|كَهُمُ.
  'tempel=depan': ({ isi, semua }) => tepat(isi, tempelan(semua)?.depan),
  'tempel=belakang': ({ isi, semua }) => tepat(isi, tempelan(semua)?.belakang),
};
const tepat = (isi, tempel) => Boolean(isi?.length && tempel) && isi.length === tempel.length && isi.every((p) => tempel.includes(p));

function ketukTanda(c, b, di) {
  c.bidang(b, di, ['jenis', 'judul', 'syarat', 'petunjuk', 'bukan', 'terlewat', 'soal']);
  const syarat = syaratLatihan(c, b, di);
  for (const s of syarat) if (!LETAK[s]) c.catat(di, `letak ${s} di dalam kata belum bisa diperiksa`);
  for (const k of ['petunjuk', 'bukan', 'terlewat']) c.teks(b[k], `${di}.${k}`, { maks: BATAS.umpan });
  return (s, d) => {
    if (!c.bidang(s, d, ['id', 'kata', 'jawab', 'alasan'])) return;
    // Muncul setelah dijawab, jadi istilahnya boleh bisa diketuk. Yang belum ditautkan ditautkan aplikasi.
    c.teks(s.alasan, `${d}.alasan`, { maks: BATAS.umpan, tautan: true, wajib: false });
    const kata = c.kata(s.kata, `${d}.kata`);
    if (!kata) return;
    if (kata.length !== 1) return c.catat(d, 'harus satu kata dari ayat');
    if (!c.daftar(s.kata.bagian, `${d}.kata.bagian`, 2)) return;
    if (typeof s.jawab !== 'object') return c.catat(d, 'jawab harus berupa objek');
    const ada = syarat.filter((x) => c.uji(x, kata[0], d));
    const dijawab = Object.values(s.jawab);
    if (JSON.stringify([...ada].sort()) !== JSON.stringify([...dijawab].sort())) {
      c.catat(d, `tandanya menurut data: ${ada.join(', ') || 'tidak ada'}`);
    }
    for (const [i, x] of Object.entries(s.jawab)) {
      const bagian = s.kata.bagian[i];
      const semua = c.r.potongan.get(kata[0].lokasi);
      if (!bagian || !LETAK[x]?.({ teks: bagian, semua, isi: potonganDi(semua, s.kata.bagian, Number(i)) })) c.catat(d, `bagian ${i} tidak memuat ${x}`);
    }
  };
}

function buru(c, b, di) {
  c.bidang(b, di, ['jenis', 'judul', 'syarat', 'soal']);
  const syarat = syaratLatihan(c, b, di);
  const jenis = new Set(syarat.map((x) => c.r.syarat.syarat[x].berarti));
  if (jenis.size > 1) c.catat(di, 'semua syaratnya harus berarti jenis kata yang sama');
  if (jenis.has(undefined)) c.catat(di, 'syaratnya belum punya `berarti` di syarat.json');
  return (s, d) => {
    if (!c.bidang(s, d, ['id', 'ayat', 'petunjuk', 'jawab', 'umpan', 'alasan'], ['arti'])) return;
    c.teks(s.petunjuk, `${d}.petunjuk`, { maks: BATAS.umpan });
    c.teks(s.alasan, `${d}.alasan`, { maks: BATAS.umpan });
    const ayat = c.ayat(s.ayat, `${d}.ayat`);
    if (!ayat.size || !c.daftar(s.jawab, `${d}.jawab`)) return;
    // Satu ubin tidak boleh berisi huruf dan kata lain sekaligus.
    if (jenis.has('huruf')) {
      for (const k of ayat.values()) {
        if (k.jenis !== 'huruf' && c.r.diawaliHuruf.has(k.lokasi)) c.catat(d, `${k.teks} (${k.lokasi}) memuat huruf yang menempel, pakai ayat lain`);
      }
    }
    const sasaran = [...ayat.values()].filter((k) => syarat.map((x) => c.uji(x, k, d)).includes(true));
    if (JSON.stringify(sasaran.map((k) => k.lokasi)) !== JSON.stringify(s.jawab)) {
      c.catat(d, `jawabannya menurut data: ${sasaran.map((k) => k.lokasi).join(', ') || 'tidak ada'}`);
    }
    for (const lokasi of ayat.keys()) c.teks(s.umpan[lokasi], `${d}.umpan.${lokasi}`, { maks: BATAS.umpan });
    for (const lokasi of Object.keys(s.umpan)) if (!ayat.has(lokasi)) c.catat(d, `umpan ${lokasi} tidak ada di ayatnya`);
    if (s.arti !== undefined && c.bidang(s.arti, `${d}.arti`, ['ayat', 'teks'])) {
      const { ayat: nomor, teks } = s.arti;
      if (![...ayat.keys()].some((l) => l.startsWith(`${nomor}:`))) c.catat(d, `arti ${nomor} bukan arti ayat di soal ini`);
      // Nomor catatan kaki seperti [8] tidak ikut ditampilkan.
      else if (teks !== c.r.arti[nomor]?.arti.replace(/\[\d+\]/g, '')) c.catat(d, `arti ${nomor} tidak sama dengan terjemahannya`);
      else if (teks.length > BATAS.isi) c.catat(d, `arti ${nomor} ${teks.length} huruf, batasnya ${BATAS.isi}`);
    }
  };
}

const JENIS_KATA = ['isim', 'fiil', 'huruf'];

/** Potongan kata di sumber yang tepat ditutupi bagian ke-`n`. null kalau batasnya tidak sama. */
function potonganDi(potongan, bagian, n) {
  const awal = bagian.slice(0, n).join('').length;
  const akhir = awal + bagian[n].length;
  const isi = [];
  let letak = 0;
  for (const p of potongan) {
    const ujung = letak + p.teks.length;
    if (letak >= awal && ujung <= akhir) isi.push(p);
    else if (letak < akhir && ujung > awal) return null;
    letak = ujung;
  }
  return isi;
}

function pilah(c, b, di) {
  c.bidang(b, di, ['jenis', 'judul', 'soal']);
  // Ketiganya menjadi pilihan jawaban, jadi semuanya harus sudah diajarkan.
  for (const j of JENIS_KATA) c.syarat(`jenis=${j}`, di);
  return (s, d) => {
    if (!c.bidang(s, d, ['id', 'kata', 'jawab', 'alasan'])) return;
    c.teks(s.alasan, `${d}.alasan`);
    if (!JENIS_KATA.includes(s.jawab)) return c.catat(d, `jawab harus salah satu dari ${JENIS_KATA.join(', ')}`);
    muat(c, `${d}.alasan`, [`${c.r.syarat.syarat[`jenis=${s.jawab}`].nama}.`, s.alasan], BATAS.umpan);
    const kata = c.kata(s.kata, `${d}.kata`);
    if (!kata) return;
    if (kata.length !== 1) return c.catat(d, 'harus satu kata dari ayat');
    const { bagian = [s.kata.teks], tandai = [] } = s.kata;
    if (s.kata.bagian !== undefined && tandai.length !== 1) return c.catat(d, 'tandai harus menunjuk satu bagian yang menyala');
    const nyala = tandai[0] ?? 0;
    if (bagian[nyala] === undefined) return;
    const isi = potonganDi(c.r.potongan.get(kata[0].lokasi), bagian, nyala);
    if (!isi) return c.catat(d, `${bagian[nyala]} tidak dipotong di batas katanya`);
    // ال mengikuti isimnya. Selain itu, yang menyala tidak boleh berisi dua jenis kata.
    const ada = [...new Set(isi.filter((p) => p.kelas !== 'DET').map((p) => p.jenis))];
    if (ada.length > 1) c.catat(d, `${bagian[nyala]} berisi ${ada.join(' dan ')}, potong lalu nyalakan satu saja`);
    else if (ada[0] !== s.jawab) c.catat(d, `${bagian[nyala]} menurut data: ${ada[0] ?? 'tidak bisa ditanyakan'}`);
  };
}

function tashrif(c, b, di) {
  c.bidang(b, di, ['jenis', 'judul', 'petunjuk', 'soal']);
  c.teks(b.petunjuk, `${di}.petunjuk`, { maks: BATAS.umpan });
  const semuaSyarat = c.r.syarat.syarat;
  return (s, d) => {
    if (!c.bidang(s, d, ['id', 'akar', 'syarat', 'pilihan', 'jawab', 'alasan'])) return;
    c.teks(s.alasan, `${d}.alasan`, { isian: ['awalan', 'akhiran', 'pelaku'] });
    if (!c.syarat(s.syarat, d)) return;
    const { nama, bentuk } = semuaSyarat[s.syarat];
    if (!bentuk) return c.catat(d, `syarat ${s.syarat} tidak menyebut pelaku`);
    const judul = panjang(`${b.judul} “${nama}”`);
    if (judul > BATAS.judul) c.catat(d, `judul dengan pelakunya ${judul} huruf, batasnya ${BATAS.judul}`);
    if (!c.daftar(s.pilihan, `${d}.pilihan`, 4, 4) || !c.nomor(s.jawab, s.pilihan, d)) return;
    if (new Set(s.pilihan.map((p) => p?.teks)).size < 4) c.catat(d, 'ada pilihan yang sama');
    const kunci = bacaBentuk(bentuk);
    const wazan = new Set();
    s.pilihan.forEach((p, i) => {
      const dp = `${d}.pilihan[${i}]`;
      const kata = c.kata(p, dp);
      if (!kata) return;
      if (kata.length !== 1) return c.catat(dp, 'harus satu kata dari ayat');
      const [k] = kata;
      const tolak = tolakTashrif(k, s.akar, c.r.potongan.get(k.lokasi));
      if (tolak) return c.catat(dp, `${k.teks} ${tolak}`);
      const ini = bacaBentuk(k.bentuk);
      wazan.add(ini.wazan);
      if (ini.waktu !== kunci.waktu) c.catat(dp, `${k.teks} bukan ${kunci.waktu} seperti kuncinya`);
      // Pilihan yang keliru pun bentuknya harus sudah diajarkan.
      const pelaku = Object.keys(semuaSyarat).find((x) => semuaSyarat[x].bentuk && penuhi(x, k, c.r));
      if (!pelaku) c.catat(dp, `pelaku ${k.teks} belum ada di syarat.json`);
      else c.syarat(pelaku, dp);
      const ya = c.uji(s.syarat, k, dp);
      if (ya !== null && ya !== (i === s.jawab)) {
        c.catat(dp, `${k.teks} ${ya ? 'juga memenuhi' : 'tidak memenuhi'} ${s.syarat} menurut data`);
      } else if (!ya && tulisanPelaku(ini) === tulisanPelaku(kunci)) {
        c.catat(dp, `${k.teks} juga bisa berarti “${nama}”`);
      }
      if (i !== s.jawab) return;
      const [surah, ayat] = k.lokasi.split(':');
      const alasan = isi(s.alasan, { ...pecahBentuk(k.teks, s.akar), pelaku: nama });
      const letak = `ada di ${c.r.surah.nama[surah]} ayat ${ayat}.`;
      muat(c, d, [alasan, `Bentuk ini ${letak}`], BATAS.umpan);
      muat(c, d, [`Jawabannya ${k.teks},`, letak, alasan, 'Soal ini muncul lagi di akhir.'], BATAS.umpanTashrif);
    });
    if (wazan.size > 1) c.catat(d, 'semua pilihan harus dari bentuk dasar yang sama');
  };
}

export const CEK = { 'pilih-kata': pilihKata, 'pilih-arti': pilihArti };
export const LATIHAN = { 'ketuk-tanda': ketukTanda, buru, pilah, 'pasang-arti': pasangArti, 'arti-ayat': artiAyat, tashrif, akar, 'pilih-arab': pilihArab, 'cari-arti': cariArti, kenapa, kembar };

/** Lokasi kata yang ditanyakan, untuk hasil penutup. Jenis yang tidak menunjuk ayat tidak perlu didaftarkan. */
export const DITANYA = {
  'ketuk-tanda': (s) => [s.kata.lokasi],
  buru: (s) => s.jawab,
  pilah: (s) => [s.kata.lokasi],
  akar: (s) => [s.kata.lokasi],
  kenapa: (s) => [s.kata.lokasi],
  kembar: (s) => [s.pilihan[s.jawab].lokasi],
  'arti-ayat': (s) => [s.nyala],
  'cari-arti': (s) => [s.cari],
};

/** Isian yang boleh ada di judul latihan, diisi dari soalnya. */
const ISIAN_JUDUL = { 'cari-arti': ['arti'], kenapa: ['harakat'], kembar: ['syarat'] };

/** Memeriksa satu cek paham atau satu latihan, lalu semua soalnya. */
export function periksaBabak(c, b, di, jenis, minimal = 1) {
  if (!Object.hasOwn(jenis, b?.jenis ?? '')) return c.catat(di, `jenis ${b?.jenis} belum terdaftar`);
  if (jenis === CEK) {
    c.teks(b.tanya, `${di}.tanya`, { maks: BATAS.tanya });
    c.teks(b.lulus, `${di}.lulus`, { maks: BATAS.umpan });
  } else c.teks(b.judul, `${di}.judul`, { maks: BATAS.judul, isian: ISIAN_JUDUL[b.jenis] ?? [] });
  const periksaSoal = jenis[b.jenis](c, b, di);
  if (!c.daftar(b.soal, `${di}.soal`, minimal)) return;
  b.soal.forEach((s, i) => {
    const d = `${di}.soal[${i}]`;
    c.idSoal(s?.id, d);
    periksaSoal(s, d);
  });
}
