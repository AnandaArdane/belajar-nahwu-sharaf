// Bentuk berkas hasil saringan.
import { readFileSync } from 'node:fs';
import { AKAR_REPO, hakCipta } from '../kata/sumber.mjs';
import { KOLOM_LOLOS, KOLOM_SISIH } from './saring.mjs';

export const VERSI_FORMAT = 1;
const LISENSI = `${AKAR_REPO}data/sumber/quranic-treebank/LICENSE`;

function tsv(kolom, baris) {
  const kepala = [
    `# format: ${VERSI_FORMAT}`,
    '# Dibuat oleh alat/irab-isim/susun.mjs dari data/olahan/potongan.tsv dan data/sumber/quranic-treebank.',
    '# Jangan diubah dengan tangan. Penjelasan kolom: alat/irab-isim/README.md',
    ...hakCipta().flat(),
    '# Quranic Treebank, https://github.com/NoorBayan/Quranic',
    ...readFileSync(LISENSI, 'utf8').split(/\r?\n/).filter(Boolean),
  ].map((b) => (b.startsWith('#') ? b : `# ${b}`));
  return `${[...kepala, kolom.join('\t'), ...baris.map((b) => kolom.map((k) => b[k]).join('\t'))].join('\n')}\n`;
}

/** Nama berkas di data/olahan dan isinya. */
export const tulis = ({ lolos, sisih }) => ({
  'irab-isim.tsv': tsv(KOLOM_LOLOS, lolos),
  'irab-isim-disisihkan.tsv': tsv(KOLOM_SISIH, sisih),
});
