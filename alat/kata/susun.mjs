// Menulis data/olahan/kata.tsv dan data/olahan/potongan.tsv.
import { mkdirSync, writeFileSync } from 'node:fs';
import { AKAR_REPO, bacaMorfologi, bacaTanzil } from './sumber.mjs';
import { KOLOM_KATA, KOLOM_POTONGAN, susun, tulisTsv } from './tabel.mjs';

const { kata, potongan } = susun(bacaTanzil(), bacaMorfologi());
const folder = `${AKAR_REPO}data/olahan`;
mkdirSync(folder, { recursive: true });
writeFileSync(`${folder}/kata.tsv`, tulisTsv(KOLOM_KATA, kata));
writeFileSync(`${folder}/potongan.tsv`, tulisTsv(KOLOM_POTONGAN, potongan));
console.log(`${kata.length} kata, ${potongan.length} potongan`);
