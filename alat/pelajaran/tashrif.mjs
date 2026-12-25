// Memecah bentuk fi'il menjadi awalan, akar, dan akhiran untuk latihan `tashrif`.
// Pemecahannya sama dengan `BentukTashrif` di lib/latihan/tashrif.dart.

const dasar = (huruf) => huruf[0].replace(/[أإؤئ]/, 'ء');

/** Kosong kalau huruf akarnya tidak tampak berurutan, misalnya قَالَ dari ق و ل. */
export function pecahBentuk(teks, akar) {
  const huruf = teks.match(/[^\p{M}]\p{M}*/gu) ?? [];
  const dicari = akar.split(' ');
  const awal = huruf.findIndex((_, i) => dicari.every((a, n) => huruf[i + n] && dasar(huruf[i + n]) === a));
  if (awal < 0) return null;
  const akhir = awal + dicari.length;
  const harakat = huruf[akhir - 1].slice(1);
  const sisa = huruf.slice(akhir).join('');
  // Harakatnya diberi tempat sendiri, supaya tidak bertumpuk dengan harakat ن dan ت.
  const jarak = harakat && /^[نت]/.test(sisa) ? 'ـ' : '';
  return { awalan: huruf.slice(0, awal).join(''), akhiran: sisa ? `ـ${harakat}${jarak}${sisa}` : `ــ${harakat}ــ` };
}

/** Nilai kolom `bentuk` sebagai objek. */
export const bacaBentuk = (bentuk) => (bentuk === '-' ? {} : Object.fromEntries(bentuk.split(';').map((b) => b.split('='))));

/** Pelaku yang tulisan mudhari'nya selalu sama, misalnya تَعْبُدُ untuk "kamu" dan "dia perempuan". */
export function tulisanPelaku({ waktu, orang, jins, jumlah }) {
  if (waktu === 'mudhari') {
    if (jumlah === 'dua' && (orang === '2' || jins === 'pr')) return 'ta-dua';
    if (jumlah === 'satu' && ((orang === '2' && jins === 'lk') || (orang === '3' && jins === 'pr'))) return 'ta-satu';
  }
  return [orang, jins, jumlah].join();
}

const AWALAN = {
  madhi: /^$/,
  mudhari: /^[أنيت][\u064E\u064F]$/,
  amr: /^([ٱأ]\p{M}*)?$/u,
};

/** Alasan kata ini tidak bisa dipakai di mesin tashrif, atau null. */
export function tolakTashrif(k, akar, potongan) {
  const b = bacaBentuk(k.bentuk);
  if (k.jenis !== 'fiil') return "bukan fi'il";
  if (k.akar !== akar) return `akarnya ${k.akar}`;
  if (b.bina) return "pelakunya tidak disebut (majhul)";
  if (b.irab) return `akhirannya berubah karena ${b.irab}`;
  const [inti, ...lain] = potongan;
  const pelaku = ({ orang, jins, jumlah }) => [orang, jins, jumlah].join();
  // Akhiran kata ganti yang bukan pelakunya adalah yang dikenai perbuatan.
  const tanpaAkhiran = b.jumlah === 'satu' && b.orang === '3';
  const menempel =
    inti.peran !== 'inti' ||
    lain.length > 1 ||
    lain.some((p) => p.kelas !== 'PRON' || tanpaAkhiran || pelaku(bacaBentuk(p.bentuk)) !== pelaku(b));
  if (menempel) return 'memuat kata lain yang menempel';
  const pecah = pecahBentuk(k.teks, akar);
  if (!pecah) return 'huruf akarnya tidak tampak berurutan';
  if (!AWALAN[b.waktu].test(pecah.awalan)) return `awalannya ${pecah.awalan || 'kosong'}, bukan awalan ${b.waktu} biasa`;
  return null;
}
