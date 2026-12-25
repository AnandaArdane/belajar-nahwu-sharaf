// Membandingkan dua gambar menurut aturan pixel perfect di CLAUDE.md:
// bidang warna harus sama persis, letak boleh bergeser paling banyak 1 px,
// dan beda halus di tepi huruf atau lengkung boleh.
import { readFileSync } from 'node:fs';
import { PNG } from 'pngjs';

const GESER = 1;
// Seberapa jauh warna piksel tepi boleh keluar dari rentang warna di sekitarnya, per kanal.
const BEDA_TEPI = 64;
const JARAK_DAERAH = 6;
// Batas luas daerah, diukur dari layar Flutter sungguhan. Flutter dan Chromium membulatkan letak huruf
// secara berbeda, dan itu menyisakan daerah sampai 15 piksel. Teks yang bergeser 2 px menyisakan
// 25 piksel atau lebih.
const LUAS_GESER = 20;
// Isi yang hilang bisa sekecil harakat atau titik di huruf 13 px. Karena itu dicari terpisah: warna yang
// tidak punya padanan bahkan di dalam jarak 2 px, yang tidak pernah muncul hanya karena pembulatan.
const JARAK_HILANG = 2;
// Garis huruf selebar 1 px yang jatuh di antara dua piksel tampil setengah gelap di keduanya.
const BEDA_HILANG = 128;
const LUAS_HILANG = 3;

export const bacaPng = (jalur) => PNG.sync.read(readFileSync(jalur));

// Nilai terkecil dan terbesar tiap kanal di dalam jarak `jarak` dari setiap piksel.
function rentang({ data, width: w, height: h }, jarak) {
  const min = new Uint8Array(w * h * 3);
  const maks = new Uint8Array(w * h * 3);
  for (let y = 0; y < h; y++) {
    for (let x = 0; x < w; x++) {
      for (let k = 0; k < 3; k++) {
        let a = 255;
        let b = 0;
        for (let v = Math.max(0, y - jarak); v <= Math.min(h - 1, y + jarak); v++) {
          for (let u = Math.max(0, x - jarak); u <= Math.min(w - 1, x + jarak); u++) {
            const n = data[(v * w + u) * 4 + k];
            if (n < a) a = n;
            if (n > b) b = n;
          }
        }
        min[(y * w + x) * 3 + k] = a;
        maks[(y * w + x) * 3 + k] = b;
      }
    }
  }
  return { min, maks };
}

// Piksel di tengah bidang: semua tetangganya sewarna.
function polos({ min, maks }, i) {
  return min[i * 3] === maks[i * 3] && min[i * 3 + 1] === maks[i * 3 + 1] && min[i * 3 + 2] === maks[i * 3 + 2];
}

function adaWarna({ data, width: w, height: h }, x, y, r, g, b) {
  for (let v = Math.max(0, y - GESER); v <= Math.min(h - 1, y + GESER); v++) {
    for (let u = Math.max(0, x - GESER); u <= Math.min(w - 1, x + GESER); u++) {
      const j = (v * w + u) * 4;
      if (data[j] === r && data[j + 1] === g && data[j + 2] === b) return true;
    }
  }
  return false;
}

// Piksel `dari` yang warnanya di luar rentang warna `rentangKe`.
function diLuar({ data }, i, rentangKe, batas) {
  for (let k = 0; k < 3; k++) {
    const n = data[i * 4 + k];
    if (rentangKe.min[i * 3 + k] - n > batas || n - rentangKe.maks[i * 3 + k] > batas) return true;
  }
  return false;
}

function tandaiGeser(dari, rentangDari, ke, rentangKe, beda) {
  const { data, width: w, height: h } = dari;
  for (let y = 0; y < h; y++) {
    for (let x = 0; x < w; x++) {
      const i = y * w + x;
      const berbeda = polos(rentangDari, i)
        ? !adaWarna(ke, x, y, data[i * 4], data[i * 4 + 1], data[i * 4 + 2])
        : diLuar(dari, i, rentangKe, BEDA_TEPI);
      if (berbeda) beda[i] = 1;
    }
  }
}

function tandaiHilang(dari, rentangKe, beda) {
  for (let i = 0; i < beda.length; i++) if (diLuar(dari, i, rentangKe, BEDA_HILANG)) beda[i] = 1;
}

function kelompokkan(beda, w, h) {
  const daerah = [];
  const sudah = new Uint8Array(w * h);
  for (let awal = 0; awal < beda.length; awal++) {
    if (!beda[awal] || sudah[awal]) continue;
    sudah[awal] = 1;
    const tumpukan = [awal];
    const d = { x0: w, y0: h, x1: 0, y1: 0, luas: 0, piksel: [] };
    while (tumpukan.length) {
      const i = tumpukan.pop();
      const x = i % w;
      const y = (i - x) / w;
      d.luas++;
      d.piksel.push(i);
      d.x0 = Math.min(d.x0, x);
      d.y0 = Math.min(d.y0, y);
      d.x1 = Math.max(d.x1, x);
      d.y1 = Math.max(d.y1, y);
      for (let v = Math.max(0, y - JARAK_DAERAH); v <= Math.min(h - 1, y + JARAK_DAERAH); v++) {
        for (let u = Math.max(0, x - JARAK_DAERAH); u <= Math.min(w - 1, x + JARAK_DAERAH); u++) {
          const j = v * w + u;
          if (beda[j] && !sudah[j]) {
            sudah[j] = 1;
            tumpukan.push(j);
          }
        }
      }
    }
    daerah.push(d);
  }
  return daerah;
}

// `kecuali` berisi kotak { x, y, lebar, tinggi } yang sengaja berbeda dari desain.
export function bandingkan(acuan, layar, kecuali = []) {
  const { width: w, height: h } = acuan;
  if (layar.width !== w || layar.height !== h) {
    throw new Error(`ukurannya ${layar.width} × ${layar.height}, seharusnya ${w} × ${h}`);
  }
  const cari = (tandai, luasMinimum) => {
    const beda = new Uint8Array(w * h);
    tandai(beda);
    for (const k of kecuali) {
      for (let y = Math.max(0, k.y); y < Math.min(h, k.y + k.tinggi); y++) {
        for (let x = Math.max(0, k.x); x < Math.min(w, k.x + k.lebar); x++) beda[y * w + x] = 0;
      }
    }
    return kelompokkan(beda, w, h).filter((d) => d.luas >= luasMinimum);
  };
  const dekatAcuan = rentang(acuan, GESER);
  const dekatLayar = rentang(layar, GESER);
  const geser = cari((beda) => {
    tandaiGeser(acuan, dekatAcuan, layar, dekatLayar, beda);
    tandaiGeser(layar, dekatLayar, acuan, dekatAcuan, beda);
  }, LUAS_GESER);
  const hilang = cari((beda) => {
    tandaiHilang(acuan, rentang(layar, JARAK_HILANG), beda);
    tandaiHilang(layar, rentang(acuan, JARAK_HILANG), beda);
  }, LUAS_HILANG);
  // Daerah yang sudah tercakup di hasil pertama tidak dilaporkan dua kali.
  const diDalam = (d, g) => d.x0 >= g.x0 && d.y0 >= g.y0 && d.x1 <= g.x1 && d.y1 <= g.y1;
  return [...geser, ...hilang.filter((d) => !geser.some((g) => diDalam(d, g)))].sort((a, b) => b.luas - a.luas);
}

// Desain, layar aplikasi, dan letak perbedaannya, berdampingan.
export function gambarBanding(acuan, layar, daerah) {
  const { width: w, height: h } = acuan;
  const jeda = 16;
  const hasil = new PNG({ width: w * 3 + jeda * 2, height: h });
  hasil.data.fill(255);
  PNG.bitblt(acuan, hasil, 0, 0, w, h, 0, 0);
  PNG.bitblt(layar, hasil, 0, 0, w, h, w + jeda, 0);
  const kiri = (w + jeda) * 2;
  const warnai = (x, y, warna) => hasil.data.set([...warna, 255], (y * hasil.width + kiri + x) * 4);
  for (let y = 0; y < h; y++) {
    for (let x = 0; x < w; x++) {
      const i = (y * w + x) * 4;
      const abu = Math.round(200 + (layar.data[i] + layar.data[i + 1] + layar.data[i + 2]) / 3 / 5);
      warnai(x, y, [abu, abu, abu]);
    }
  }
  for (const d of daerah) for (const i of d.piksel) warnai(i % w, Math.floor(i / w), [220, 0, 0]);
  return PNG.sync.write(hasil);
}

// Chromium menghasilkan tepi lengkung yang sedikit berbeda setiap kali menggambar.
// Acuan lama dipertahankan kalau bedanya hanya itu, supaya riwayat git tidak penuh perubahan semu.
export function hanyaDerau(lama, baru) {
  if (lama.width !== baru.width || lama.height !== baru.height) return false;
  const r = rentang(lama, GESER);
  for (let i = 0; i < lama.width * lama.height; i++) {
    const selisih = Math.max(...[0, 1, 2].map((k) => Math.abs(lama.data[i * 4 + k] - baru.data[i * 4 + k])));
    if (selisih > (polos(r, i) ? 0 : BEDA_TEPI)) return false;
  }
  return true;
}
