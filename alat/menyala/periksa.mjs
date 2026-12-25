// Memastikan data/materi/menyala.json sesuai dengan data yang sekarang.
import { bacaBerkas, susunBerkas } from './susun.mjs';

if (bacaBerkas() !== susunBerkas()) {
  console.error('data/materi/menyala.json tidak sesuai dengan datanya. Jalankan npm run susun, lalu periksa perubahannya.');
  process.exit(1);
}
console.log('Lulus: kata yang menyala sesuai dengan kosakata, syarat, dan kurikulum.');
