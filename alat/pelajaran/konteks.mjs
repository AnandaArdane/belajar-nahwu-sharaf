// Pemeriksaan yang dipakai bersama oleh pelajaran, penutup, dan semua jenis latihan.
import { kataDi, penuhiPilihan, rapikanIstilah, tampakSama } from './rujukan.mjs';

export const FORMAT = 1;

// Batas panjang di layar 390 × 844, dari pola layar B2. Harakat tidak dihitung.
export const BATAS = {
  judul: 48, // 2 baris
  tanya: 26, // 1 baris
  isi: 160,
  pilihan: 25,
  umpan: 120, // 3 baris
  umpanBeruntun: 200, // 5 baris
  umpanTashrif: 170, // 4 baris
  arabDaftar: 14,
  kenapaAyat: 70, // 2 baris di latihan kenapa
  kaidah: 60, // 2 baris
  bantuan: 34, // 1 baris di latihan bedah, tanpa kata Arab di sampingnya
  tahap: 30, // 1 baris di atas judul pelajaran
  jalur: 40, // 2 baris di jalur belajar
  gambaran: 125, // 3 baris di penjelasan singkat
  poin: 35, // 1 baris
  pendek: 25, // 1 baris di atas garis kemajuan
  penutup: 31, // sesudah “Penutup: ” di jalur belajar
  sebutan: 16, // sesudah “Lanjut ke” di tombol
  teoriArti: 75, // 3 baris di kartu arti
  teoriIsi: 115, // 4 baris di kartu arti
  teoriCatatan: 120, // 4 baris bersama label tebalnya
  teoriBaris: 34, // 2 baris di samping kata
  teoriKet: 48,
  teoriMinta: 60, // 2 baris
  rujukan: 60, // 2 baris
  uraiJudul: 48, // 2 baris
  uraiIsi: 200, // 5 sampai 6 baris
  uraiAyat: 60, // 3 baris
  uraiBaca: 28,
};

export const panjang = (s) => s.replace(/\{[^|{}]*\|([^{}]*)\}/g, '$1').replace(/[\p{M}\u0640]/gu, '').length;
const objek = (o) => o !== null && typeof o === 'object' && !Array.isArray(o);

export class Konteks {
  /**
   * `sampai` adalah id pelajaran terakhir yang sudah diajarkan saat berkas ini dibuka. `berTooltip` untuk
   * berkas yang tampil di layar belajar: istilah Arabnya harus punya ringkasan dan bisa diketuk.
   */
  constructor(rujukan, sampai, { berTooltip = false } = {}) {
    this.r = rujukan;
    this.sampai = sampai;
    this.masalah = [];
    this.id = new Set();
    const istilah = daftarIstilah(rujukan);
    // “nun taukid” sudah diajarkan di 7.5, walaupun “taukid” saja baru di 10.9.
    this.istilahNanti = istilah
      .filter((i) => !this.sudah(i.pelajaran))
      .map((i) => ({ ...i, kecuali: istilah.filter((j) => j !== i && this.sudah(j.pelajaran) && i.pola.test(rapikanIstilah(j.nama))) }));
    this.istilahTampil = berTooltip ? istilah.filter((i) => this.sudah(i.pelajaran)) : [];
  }

  catat(di, pesan) {
    this.masalah.push(`${di}: ${pesan}`);
  }

  sudah(pelajaran) {
    return this.r.urutan.get(pelajaran) <= this.r.urutan.get(this.sampai);
  }

  /** Memastikan bidangnya lengkap dan tidak ada yang salah tulis. */
  bidang(o, di, wajib, boleh = []) {
    if (!objek(o)) {
      this.catat(di, 'harus berupa objek');
      return false;
    }
    const kurang = wajib.filter((k) => o[k] === undefined);
    for (const k of kurang) this.catat(di, `${k} belum diisi`);
    for (const k of Object.keys(o)) {
      if (!wajib.includes(k) && !boleh.includes(k)) this.catat(di, `${k} tidak dikenal`);
    }
    return !kurang.length;
  }

  daftar(d, di, min = 1, maks = Infinity) {
    if (Array.isArray(d) && d.length >= min && d.length <= maks) return true;
    const jumlah = min === maks ? `${min}` : maks === Infinity ? `minimal ${min}` : `${min} sampai ${maks}`;
    this.catat(di, `harus berupa daftar berisi ${jumlah}`);
    return false;
  }

  idSoal(id, di) {
    if (typeof id !== 'string' || !/^[a-z0-9-]+$/.test(id)) this.catat(di, 'id kosong atau salah tulis');
    else if (this.id.has(id)) this.catat(di, `id ${id} sudah dipakai`);
    this.id.add(id);
  }

  /**
   * Teks untuk pengguna. `isian` adalah nama isian seperti {kunci} yang boleh dipakai.
   * `tautan` mengizinkan istilah {id|teks} yang bisa diketuk, hanya di penjelasan.
   * `wajib` mengharuskan sebutan pertama setiap istilah ditautkan.
   */
  teks(s, di, { maks, isian = [], tautan = false, wajib = tautan, bentuk = false } = {}) {
    if (typeof s !== 'string' || !s.trim()) {
      this.catat(di, 'teksnya kosong');
      return;
    }
    const polos = s.replace(/\{([^{}]*)\}/g, (_, dalam) => {
      const [id, kata] = dalam.split('|');
      if (kata === undefined) {
        if (!isian.includes(id)) this.catat(di, `isian {${id}} tidak dikenal`);
      } else if (!tautan) this.catat(di, `istilah {${dalam}} tidak bisa diketuk di sini`);
      else if (!kata || !this.r.istilah.istilah[id]?.arti) this.catat(di, `istilah ${id} belum punya ringkasan`);
      return ' ';
    });
    if (/[{}]/.test(polos)) this.catat(di, 'kurung kurawalnya tidak berpasangan');
    if (maks && panjang(s) > maks) this.catat(di, `${panjang(s)} huruf, batasnya ${maks}`);
    this.arab(polos, di, bentuk);
    const rapi = rapikanIstilah(polos);
    for (const i of this.istilahNanti) {
      const sisa = i.kecuali.reduce((t, j) => t.replace(new RegExp(j.pola, 'gu'), ' '), rapi);
      if (i.pola.test(sisa)) this.catat(di, `“${i.nama}” baru diajarkan di ${i.pelajaran}`);
    }
    this.tooltip(s, di, wajib);
  }

  /** Istilah Arab yang tampil harus punya ringkasan, dan sebutan pertamanya di setiap penjelasan harus bisa diketuk. */
  tooltip(s, di, wajib) {
    let sisa = rapikanIstilah(s.replace(/\{([^|{}]*)\|[^{}]*\}/g, '<$1>'));
    for (const i of this.istilahTampil) {
      const letak = sisa.search(i.pola);
      if (letak < 0) continue;
      const tertaut = sisa.indexOf(`<${i.id}>`);
      if (!i.arti) this.catat(di, `istilah “${i.nama}” belum punya ringkasan di istilah.json`);
      else if (wajib && (tertaut < 0 || letak < tertaut)) {
        this.catat(di, `“${i.nama}” harus bisa diketuk di sebutan pertamanya, tulis {${i.id}|${i.nama.toLowerCase()}}`);
      }
      sisa = sisa.replace(new RegExp(i.pola, 'gu'), ' ');
    }
  }

  /** Bentuk contoh, atau nama wazan, yang terdaftar di bentuk.json dengan rujukannya. */
  bentukAda(teks) {
    return ['bentuk', 'wazan'].some((b) => Object.hasOwn(this.r.bentuk[b] ?? {}, teks));
  }

  /** Kata berharakat di dalam kalimat harus sama persis dengan data. Huruf lepas dan ال boleh. */
  arab(s, di, bentuk = false) {
    for (const [k] of s.matchAll(/[\p{Script=Arabic}\p{M}\u0640]+/gu)) {
      const kata = k.replace(/[،؟؛]/g, '');
      if (!/\p{M}/u.test(kata)) continue;
      if (bentuk && this.bentukAda(kata)) continue;
      if (!this.r.tulisan.has(kata) && !this.r.tulisan.has(kata.replace(/\u0640$/, ''))) {
        this.catat(di, `${kata} tidak ada di data al-Quran atau kosakata`);
      }
    }
  }

  surah(lokasi, di) {
    if (!this.r.surah.nama[lokasi.split(':')[0]]) this.catat(di, `nama surah ${lokasi} belum ada`);
  }

  /** Teks harus sama persis dengan lokasinya. Mengembalikan daftar katanya, atau null. */
  cocok(lokasi, teks, di) {
    const kata = kataDi(lokasi, this.r);
    if (!kata) {
      this.catat(di, `lokasi ${lokasi} tidak ada`);
      return null;
    }
    const seharusnya = kata.map((k) => k.teks).join(' ');
    if (teks !== seharusnya) {
      const sebab = tampakSama(teks, seharusnya) ? ', urutan harakat atau garis sambungnya berbeda. Salin dari data' : '';
      this.catat(di, `${teks} tidak sama dengan ${lokasi} (${seharusnya})${sebab}`);
      return null;
    }
    this.surah(lokasi, di);
    return kata;
  }

  /** Ayat yang ditampilkan per kata, tanda waqafnya ikut. Mengembalikan Map lokasi ke kata. */
  ayat(daftar, di) {
    const isi = new Map();
    if (!this.daftar(daftar, di)) return isi;
    daftar.forEach((a, i) => {
      const d = `${di}[${i}]`;
      if (!this.bidang(a, d, ['lokasi', 'kata']) || !this.daftar(a.kata, `${d}.kata`)) return;
      const kata = kataDi(a.lokasi, this.r);
      if (!kata) return this.catat(d, `lokasi ${a.lokasi} tidak ada`);
      this.surah(a.lokasi, d);
      const teks = kata.map((k) => (k.tanda === '-' ? k.teks : `${k.teks} ${k.tanda}`));
      if (JSON.stringify(teks) !== JSON.stringify(a.kata)) {
        return this.catat(d, `katanya tidak sama dengan ${a.lokasi} (${teks.join(' | ')})`);
      }
      for (const k of kata) isi.set(k.lokasi, k);
    });
    return isi;
  }

  /** Arti ayat yang tampil di satu soal, { ayat, teks }. Harus sama dengan terjemahannya. */
  artiSoal(arti, ayat, d) {
    if (!this.bidang(arti, d, ['ayat', 'teks'])) return;
    const { ayat: nomor, teks } = arti;
    if (![...ayat.keys()].some((l) => l.startsWith(`${nomor}:`))) this.catat(d, `arti ${nomor} bukan arti ayat di soal ini`);
    // Nomor catatan kaki seperti [8] tidak ikut ditampilkan.
    else if (teks !== this.r.arti[nomor]?.arti.replace(/\[\d+\]/g, '')) this.catat(d, `arti ${nomor} tidak sama dengan terjemahannya`);
    else if (teks.length > BATAS.isi) this.catat(d, `arti ${nomor} ${teks.length} huruf, batasnya ${BATAS.isi}`);
  }

  /** Kosakata yang sudah diajarkan, atau null. */
  kosakata(id, di) {
    const k = this.r.kosakata.get(id);
    if (!k) this.catat(di, `kosakata ${id} tidak ada`);
    else if (!this.sudah(k.pelajaran)) this.catat(di, `kata ${id} baru diajarkan di ${k.pelajaran}`);
    else return k;
    return null;
  }

  /**
   * Kata Arab di layar: { lokasi, teks } dari ayat, atau { kosakata }.
   * Di uraian teori boleh juga { bentuk }, yaitu bentuk contoh yang terdaftar di bentuk.json dengan rujukannya.
   * `contohBentuk: 'tanpaAyat'` hanya menerima bentuk yang alasannya ditulis di `tanpaAyat` di berkas itu.
   * `bagian` memotong tulisannya, dan `tandai` menyebut nomor bagian yang diwarnai.
   */
  kata(w, di, { maks, boleh = [], bebas = false, contohBentuk = false } = {}) {
    if (!objek(w)) {
      this.catat(di, 'harus berupa objek');
      return null;
    }
    const dariKosakata = w.kosakata !== undefined;
    const contoh = w.bentuk !== undefined;
    const lengkap = this.bidang(w, di, contoh ? ['bentuk'] : dariKosakata ? ['kosakata'] : ['lokasi', 'teks'], ['bagian', 'tandai', ...boleh]);
    if (!lengkap) return null;
    let hasil;
    let teks;
    if (contoh) {
      if (!contohBentuk || (contohBentuk === 'tanpaAyat' && !Object.hasOwn(this.r.bentuk.tanpaAyat ?? {}, w.bentuk))) this.catat(di, 'bentuk contoh cuma boleh di uraian');
      else if (!this.bentukAda(w.bentuk)) this.catat(di, `bentuk ${w.bentuk} belum ada di bentuk.json`);
      teks = w.bentuk;
      hasil = [];
    } else if (dariKosakata) {
      const k = bebas ? this.r.kosakata.get(w.kosakata) : this.kosakata(w.kosakata, di);
      if (!k) {
        if (bebas) this.catat(di, `kosakata ${w.kosakata} tidak ada`);
        return null;
      }
      this.surah(k.arti[0].lokasi, di);
      teks = k.ar;
      hasil = [];
    } else {
      hasil = this.cocok(w.lokasi, w.teks, di);
      teks = w.teks;
    }
    if (maks && panjang(teks) > maks) this.catat(di, `${teks} ${panjang(teks)} huruf, batasnya ${maks}`);
    if (w.bagian !== undefined && this.daftar(w.bagian, `${di}.bagian`, 2)) {
      if (w.bagian.join('') !== teks) this.catat(di, 'bagian tidak menyusun kata yang sama');
      if (w.bagian.some((b) => !b || /^[\p{M}\u0640]/u.test(b))) this.catat(di, 'bagian memisahkan harakat dari hurufnya');
    }
    if (w.tandai !== undefined && this.daftar(w.tandai, `${di}.tandai`)) {
      if (w.tandai.some((n) => w.bagian?.[n] === undefined)) this.catat(di, 'tandai menunjuk bagian yang tidak ada');
    }
    return hasil;
  }

  /** Syarat harus terdaftar dan sudah diajarkan. */
  syarat(nama, di) {
    const s = this.r.syarat.syarat[nama];
    if (!s) this.catat(di, `syarat ${nama} belum terdaftar`);
    else if (!this.sudah(s.pelajaran)) this.catat(di, `syarat ${nama} baru diajarkan di ${s.pelajaran}`);
    else return true;
    return false;
  }

  /** Jawaban satu kata menurut data. Kata yang datanya tidak jelas ditolak. */
  uji(syarat, k, di) {
    return this.ujiPilihan(syarat, [k], di);
  }

  /** Seperti `uji`, untuk pilihan yang boleh berisi dua kata. Jenisnya dilihat dari kata terakhir. */
  ujiPilihan(syarat, kata, di) {
    const ya = penuhiPilihan(syarat, kata, this.r);
    const k = kata.at(-1);
    if (ya === null) this.catat(di, `${k.teks} (${k.lokasi}) meragukan untuk ${syarat}, pakai kata lain`);
    const { berarti, menempel } = this.r.syarat.syarat[syarat];
    // Huruf boleh menempel di kata lain, misalnya بِٱلْقَلَمِ. Latihan `buru` menolaknya sendiri.
    if (ya && berarti && !menempel && k.jenis !== berarti) this.catat(di, `${k.teks} memenuhi ${syarat} tetapi bukan ${berarti}`);
    return ya;
  }

  /** Nomor jawaban harus menunjuk salah satu pilihan. */
  nomor(jawab, pilihan, di) {
    if (Number.isInteger(jawab) && jawab >= 0 && jawab < pilihan.length) return true;
    this.catat(di, `jawab ${jawab} tidak menunjuk pilihan`);
    return false;
  }
}

function daftarIstilah({ kurikulum, istilah }) {
  const semua = new Map();
  for (const p of kurikulum.pelajaran) {
    for (const i of p.istilah_baru) semua.set(rapikanIstilah(i), { nama: i, pelajaran: p.id });
  }
  for (const [id, i] of Object.entries(istilah.istilah)) {
    if (i.umum) semua.delete(rapikanIstilah(i.nama));
    else semua.set(rapikanIstilah(i.nama), { id, nama: i.nama, pelajaran: i.pelajaran, arti: i.arti });
  }
  // Nama yang lebih panjang lebih dulu, supaya “huruf jar” tidak terbaca sebagai “jar”.
  return [...semua].sort(([a], [b]) => b.length - a.length).map(([kunci, i]) => ({
    ...i,
    pola: new RegExp(`(?<![\\p{L}<])${kunci.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')}(?![\\p{L}>])`, 'u'),
  }));
}
