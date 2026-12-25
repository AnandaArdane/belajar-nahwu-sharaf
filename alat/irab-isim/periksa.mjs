// Memastikan berkas yang tersimpan sama dengan hasil penyaringan ulang.
import { readFileSync } from 'node:fs';
import { bacaTabel } from '../kata/periksa.mjs';
import { AKAR_REPO } from '../kata/sumber.mjs';
import { tulis } from './berkas.mjs';
import { saring } from './saring.mjs';
import { bacaTreebank } from './treebank.mjs';

const hasil = saring(bacaTabel().potongan, await bacaTreebank());
const beda = Object.entries(tulis(hasil)).filter(
  ([nama, isi]) => readFileSync(`${AKAR_REPO}data/olahan/${nama}`, 'utf8') !== isi,
);
if (beda.length) {
  console.error(`Berbeda dari hasil penyaringan ulang: ${beda.map(([nama]) => nama).join(', ')}. Jalankan npm run susun`);
  process.exit(1);
}
console.log(`Lulus: ${hasil.lolos.length} lolos, ${hasil.sisih.length} disisihkan`);
