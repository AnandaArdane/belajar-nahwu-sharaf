// Bentuk berkas hasil saringan.
import { hakCipta } from '../kata/sumber.mjs';
import { KOLOM_LOLOS, KOLOM_SISIH } from './saring.mjs';

export const VERSI_FORMAT = 1;

function tsv(kolom, baris) {
  const kepala = [
    `# format: ${VERSI_FORMAT}`,
    '# Dibuat oleh alat/irab-fiil/susun.mjs dari data/olahan/potongan.tsv. Jangan diubah dengan tangan.',
    '# Penjelasan kolom: alat/irab-fiil/README.md',
    ...hakCipta().flat(),
  ].map((b) => (b.startsWith('#') ? b : `# ${b}`));
  return `${[...kepala, kolom.join('\t'), ...baris.map((b) => kolom.map((k) => b[k]).join('\t'))].join('\n')}\n`;
}

/** Nama berkas di data/olahan dan isinya. */
export const tulis = ({ lolos, sisih }) => ({
  'irab-fiil.tsv': tsv(KOLOM_LOLOS, lolos),
  'irab-fiil-disisihkan.tsv': tsv(KOLOM_SISIH, sisih),
});
