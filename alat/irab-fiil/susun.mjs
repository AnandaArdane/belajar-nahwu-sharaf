// Menulis data/olahan/irab-fiil.tsv dan data/olahan/irab-fiil-disisihkan.tsv.
import { writeFileSync } from 'node:fs';
import { bacaTabel } from '../kata/periksa.mjs';
import { AKAR_REPO } from '../kata/sumber.mjs';
import { tulis } from './berkas.mjs';
import { saring } from './saring.mjs';

const hasil = saring(bacaTabel().potongan);
for (const [nama, isi] of Object.entries(tulis(hasil))) {
  writeFileSync(`${AKAR_REPO}data/olahan/${nama}`, isi);
}
console.log(`${hasil.lolos.length} lolos, ${hasil.sisih.length} disisihkan`);
