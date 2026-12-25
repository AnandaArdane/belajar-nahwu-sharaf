// Membaca Quranic Treebank langsung dari arsip aslinya.
import { readFileSync } from 'node:fs';
import { createExtractorFromData } from 'node-unrar-js';
import { AKAR_REPO } from '../kata/sumber.mjs';

export const TREEBANK = `${AKAR_REPO}data/sumber/quranic-treebank/Quranic.rar`;

const KOLOM = {
  sentence_id: 'kalimat', token_id: 'token', location: 'asal', pos: 'kelas', features: 'fitur',
  nominal_case: 'kasus', rel_label: 'label', rel_label_ar: 'labelArab', ref_token_id: 'induk',
  constituent_label: 'susunan',
};

/** Satu objek per token. Token taqdir (tidak tertulis di ayat) punya asal null. */
export function uraiTreebank(isi) {
  const [kepala, ...baris] = isi.replace(/^\uFEFF/, '').split(/\r?\n/).filter(Boolean);
  const nama = kepala.split('\t');
  const letak = Object.entries(KOLOM).map(([asli, baru]) => {
    const i = nama.indexOf(asli);
    if (i < 0) throw new Error(`Kolom treebank tidak ada: ${asli}`);
    return [baru, i];
  });
  return baris.map((b) => {
    const nilai = b.split('\t');
    if (nilai.length !== nama.length) throw new Error(`Jumlah kolom treebank salah: ${b.slice(0, 80)}`);
    const t = Object.fromEntries(letak.map(([baru, i]) => [baru, nilai[i]]));
    t.asal = t.asal === '_' ? null : t.asal.slice(1, -1);
    return t;
  });
}

export async function bacaTreebank(berkas = TREEBANK) {
  const arsip = await createExtractorFromData({ data: new Uint8Array(readFileSync(berkas)).buffer });
  const [csv] = [...arsip.extract({ files: ['Quranic.csv'] }).files];
  if (!csv?.extraction) throw new Error('Quranic.csv tidak ada di arsip treebank');
  return uraiTreebank(new TextDecoder('utf-16le').decode(csv.extraction));
}
