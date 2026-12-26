// Menyusun soal `pilih-arab` dan `cari-arti` di setiap berkas bank, dari kosakata dan soal
// `arti-ayat` yang sudah dibaca satu per satu. Soal jenis lain di berkas yang sama tidak disentuh.
import { readFileSync, writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { kenalDi, mirip, terjemahan, tolakCari } from '../pelajaran/balik.mjs';
import { bacaFolder, bacaRujukan, kerangka } from '../pelajaran/rujukan.mjs';

const ARAB = {
  jenis: 'pilih-arab',
  judul: 'Mana kata Arabnya?',
  benar: '{kata} berarti {arti}, misalnya di {letak}.',
  salah: '{pilihan} berarti {artinya}.',
};
const CARI = {
  jenis: 'cari-arti',
  judul: 'Ketuk kata yang berarti “{arti}”',
  benar: '{kata} berarti {arti}.',
  salah: '{pilihan} berarti {artinya}.',
  belum: '{pilihan} belum dipelajari.',
};

/** Kata yang sama ditanyakan lagi dengan pengecoh baru, sekian pelajaran sesudah diajarkan. */
const ULANG = [0, 2, 4];

/** Pengecoh yang paling membuat berpikir: jenis katanya sama dan hurufnya banyak yang sama. */
function kemiripan(a, b, r) {
  const jenis = (k) => r.potongan.get(k.arti[0].lokasi).find((p) => p.peran === 'inti')?.jenis;
  const huruf = (k) => (/\u0640$/.test(k.ar) || jenis(k) === 'huruf' ? 'huruf' : 'lain');
  const [x, y] = [kerangka(a.ar), kerangka(b.ar)];
  const sama = [...new Set(x)].filter((h) => y.includes(h)).length;
  return (huruf(a) === huruf(b) ? 10 : 0) + sama / Math.max(x.length, y.length);
}

/** Angka tetap untuk satu id, supaya letak jawabannya tersebar tetapi hasilnya selalu sama. */
const angka = (id) => [...id].reduce((n, h) => (n * 31 + h.codePointAt(0)) % 9973, 7);

export function susunArab(pelajaran, r) {
  const diajarkan = [...r.kosakata.values()].filter((k) => r.urutan.get(k.pelajaran) <= r.urutan.get(pelajaran));
  return diajarkan.flatMap((kata) => {
    const jarak = r.urutan.get(pelajaran) - r.urutan.get(kata.pelajaran);
    const ke = ULANG.indexOf(jarak);
    if (ke < 0) return [];
    const calon = diajarkan
      .filter((k) => k !== kata && !mirip(k, kata))
      .sort((a, b) => kemiripan(kata, b, r) - kemiripan(kata, a, r));
    // Arti kedua dan seterusnya cukup ditanyakan sekali.
    return kata.arti.slice(0, ke ? 1 : undefined).map(({ arti }, n) => {
      const id = `bank-arab-${kata.id}-${pelajaran.replace('.', '-')}${n ? `-${n + 1}` : ''}`;
      // Putaran berikutnya mulai dari calon yang belum dipakai, selama masih ada.
      const awal = Math.min((ke + n) * 3, Math.max(0, calon.length - 3));
      const pilihan = calon.slice(awal, awal + 3).map((k) => k.id);
      const jawab = angka(id) % 4;
      pilihan.splice(jawab, 0, kata.id);
      return { id, arti, pilihan, jawab };
    });
  });
}

export function susunCari(berkas, r) {
  return berkas.latihan.filter((l) => l.jenis === 'arti-ayat').flatMap((l) => l.soal.flatMap((s) => {
    const { dari, teks } = s.pilihan[s.jawab];
    const letak = s.nyala.split(':').slice(0, 2).join(':');
    // Terjemahannya untuk ayat yang utuh, jadi potongan ayat tidak dipakai.
    const ayat = l.ayat.find((a) => a.lokasi === letak);
    if (!ayat || dari.length !== 1 || s.nyala.includes('-')) return [];
    const soal = { ayat: letak, cari: s.nyala, kosakata: dari[0], arti: teks };
    if (tolakCari(soal, r)) return [];
    return [{
      id: `bank-cari-${s.nyala.replaceAll(':', '-')}`,
      ...soal,
      ayat,
      terjemahan: terjemahan(letak, r),
      kenal: kenalDi(soal, r),
    }];
  }));
}

export const susun = (berkas, r) =>
  [{ ...ARAB, soal: susunArab(berkas.id, r) }, { ...CARI, soal: susunCari(berkas, r) }].filter((l) => l.soal.length);

/** Satu soal satu baris, supaya perubahannya mudah dibaca di PR. */
function tulis({ soal, ...latihan }) {
  const bidang = Object.entries(latihan).map(([k, v]) => `      ${JSON.stringify(k)}: ${JSON.stringify(v)},\n`);
  return `    {\n${bidang.join('')}      "soal": [\n${soal.map((s) => `        ${JSON.stringify(s)}`).join(',\n')}\n      ]\n    }`;
}

/** Mengganti kedua jenis di akhir `latihan`, tanpa mengubah tulisan soal lain. */
export function sisipkan(teks, latihan) {
  const awal = teks.search(/,\n    \{\n      "jenis": "(pilih-arab|cari-arti)"/);
  const sisanya = awal < 0 ? teks.slice(0, teks.lastIndexOf('\n  ]')) : teks.slice(0, awal);
  return `${[sisanya, ...latihan.map(tulis)].join(',\n')}\n  ]\n}\n`;
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  const r = bacaRujukan();
  for (const [nama, berkas] of Object.entries(bacaFolder('data/bank/'))) {
    const jalur = new URL(`../../data/bank/${nama}`, import.meta.url);
    const latihan = susun(berkas, r);
    writeFileSync(jalur, sisipkan(readFileSync(jalur, 'utf8'), latihan));
    console.log(`${nama}: ${latihan.map((l) => `${l.soal.length} ${l.jenis}`).join(', ')}`);
  }
}
