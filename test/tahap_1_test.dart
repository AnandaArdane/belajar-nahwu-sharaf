import 'package:belajar_nahwu_sharaf/data/kemajuan.dart';
import 'package:belajar_nahwu_sharaf/data/pelajaran.dart';
import 'package:belajar_nahwu_sharaf/data/pemuat.dart';
import 'package:belajar_nahwu_sharaf/data/sesi.dart';
import 'package:belajar_nahwu_sharaf/data/tanda.dart';
import 'package:belajar_nahwu_sharaf/komponen/kartu.dart';
import 'package:belajar_nahwu_sharaf/komponen/tombol.dart';
import 'package:belajar_nahwu_sharaf/latihan/cari_arti.dart';
import 'package:belajar_nahwu_sharaf/latihan/soal_beruntun.dart';
import 'package:belajar_nahwu_sharaf/layar/ayat.dart';
import 'package:belajar_nahwu_sharaf/layar/beranda.dart';
import 'package:belajar_nahwu_sharaf/layar/cek_paham.dart';
import 'package:belajar_nahwu_sharaf/layar/jalur.dart';
import 'package:belajar_nahwu_sharaf/layar/latihan.dart';
import 'package:belajar_nahwu_sharaf/layar/judul_pelajaran.dart';
import 'package:belajar_nahwu_sharaf/layar/penjelasan.dart';
import 'package:belajar_nahwu_sharaf/layar/ringkasan.dart';
import 'package:belajar_nahwu_sharaf/layar/selesai.dart';
import 'package:belajar_nahwu_sharaf/layar/tahap_selesai.dart';
import 'package:belajar_nahwu_sharaf/layar/ulang.dart';
import 'package:belajar_nahwu_sharaf/main.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'ketuk_teori.dart';
import 'materi_uji.dart';
import 'muat_huruf.dart';

/// Memainkan Tahap 1 seperti penguji: satu sesi dan satu ulangan setiap hari,
/// dari aplikasi yang baru dipasang sampai penutupnya, dengan data yang
/// sebenarnya. Aplikasinya dibuka lagi dari simpanan setiap hari.
void main() {
  setUpAll(muatHuruf);
  setUp(
    () => SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty(),
  );

  final materi = materiUji();

  for (final (nama, ukuran, keliru) in [
    ('selalu benar', const Size(390, 844), false),
    ('soal pertama keliru', const Size(390, 844), true),
    ('soal pertama keliru, layar kecil', const Size(320, 568), true),
  ]) {
    testWidgets('Tahap 1 sampai penutup, $nama', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = ukuran;
      addTearDown(tester.view.reset);

      // Mulai hari Senin.
      var hari = DateTime(2026, 12, 28, 9);
      final isi = (await tester.runAsync(Pemuat(rootBundle).isi))!;
      final tahap = isi.jalur.tahap.first;
      late Kemajuan kemajuan;

      Future<void> buka() async {
        kemajuan = await Kemajuan.buka(null, () => hari);
        await tester.pumpWidget(
          BelajarApp(
            isi,
            kemajuan,
            await DaftarTanda.buka(),
            jam: () => hari,
            key: UniqueKey(),
          ),
        );
        await tester.pumpAndSettle();
      }

      Future<void> ketuk(Finder apa) async {
        await tester.ensureVisible(apa);
        await tester.pumpAndSettle();
        await tester.tap(apa);
        await tester.pumpAndSettle();
      }

      Future<void> tombol(String teks) =>
          ketuk(find.widgetWithText(Tombol, teks).last);

      /// Mengerjakan soal pilihan arti, dan membaca ayatnya kalau ada, sampai
      /// [Layar] tampil.
      Future<void> kerjakan<Layar extends Widget>() async {
        var salah = keliru;
        while (find.byType(Layar).evaluate().isEmpty) {
          if (find.byType(LayarAyat).evaluate().isNotEmpty) {
            await tombol('Lihat arti ayat');
            await tombol('Selesai');
            continue;
          }
          final soal = tester.widget<SoalBeruntun>(find.byType(SoalBeruntun));
          await ketuk(
            find
                .byType(KartuPilihan)
                .at((soal.kunci + (salah ? 1 : 0)) % soal.pilihan.length),
          );
          salah = false;
          await ketuk(find.byType(Tombol).last);
        }
      }

      Future<void> pasangkan(Json soal) async {
        if (keliru) await tombol('Saya belum yakin');
        for (final String id in soal['kata'].skip(keliru ? 1 : 0)) {
          final kata = materi.kosakata(id);
          await ketuk(find.text(kata['ar']).first);
          await ketuk(find.text(kata['arti'][0]['arti']).first);
        }
        expect(find.text('Semua terpasang'), findsOneWidget);
        await tombol('Lanjut');
      }

      Future<void> belajar(Pelajaran p, Json json) async {
        expect(find.byType(LayarJudul), findsOneWidget);
        expect(find.text(p.judul), findsOneWidget);
        await tombol('Masuk');
        expect(find.text(p.gambaran), findsOneWidget);
        await tombol('Mulai belajar');
        await lewatiTeori(tester, p.teori!);
        for (final langkah in p.langkah) {
          expect(find.byType(LayarPenjelasan), findsOneWidget);
          // Bisa sama dengan nama materi di atasnya.
          expect(
            find.descendant(
              of: find.byType(SingleChildScrollView),
              matching: find.text(langkah.judul),
            ),
            findsOneWidget,
          );
          await ketuk(find.byType(Tombol).last);
        }
        expect(find.byType(LayarCekPaham), findsOneWidget);
        for (final (i, soal) in p.cek.soal.take(keliru ? 3 : 2).indexed) {
          if (i > 0) await tombol('Soal lain');
          final salah = keliru && i == 0;
          await ketuk(
            find
                .byType(KartuPilihan)
                .at((soal.jawab + (salah ? 1 : 0)) % soal.pilihan.length),
          );
        }
        expect(kemajuan.sudahLulus(p.id), isTrue);
        await ketuk(find.byType(Tombol).last);
        if (find.byType(LayarRingkasan).evaluate().isNotEmpty) {
          await tombol('Mulai latihan');
        }
        for (final Json latihan in json['latihan']) {
          if (latihan['jenis'] == 'pasang-arti') {
            for (final Json soal in latihan['soal']) {
              await pasangkan(soal);
            }
          }
        }
        await kerjakan<LayarSelesai>();
        await tombol('Selesai');
      }

      Future<void> ulangi() async {
        await tombol('Mulai ulangan');
        await kerjakan<LayarUlangSelesai>();
        await tombol('Lanjut');
        expect(find.byType(LayarBeranda), findsOneWidget);
      }

      /// Lebih dari dua puluh yang jatuh tempo dibagi ke beberapa ulangan.
      Future<void> ulangiSemua() async {
        while (isi.ulang.jadwal(kemajuan).jatuhTempo.isNotEmpty) {
          await ulangi();
        }
      }

      /// Satu putaran latihan dari materi yang sudah dipelajari.
      Future<void> putaran() async {
        while (find.byType(LayarLatihan).evaluate().isNotEmpty) {
          if (find.byType(SoalBeruntun).evaluate().isNotEmpty) {
            final soal = tester.widget<SoalBeruntun>(find.byType(SoalBeruntun));
            await ketuk(find.byType(KartuPilihan).at(soal.kunci));
          } else if (find.byType(SoalCari).evaluate().isNotEmpty) {
            final soal = tester.widget<SoalCari>(find.byType(SoalCari));
            await ketuk(find.byType(UbinKata).at(soal.kunci));
          } else {
            while (find.text('Semua terpasang').evaluate().isEmpty) {
              await tombol('Saya belum yakin');
            }
          }
          await ketuk(find.byType(Tombol).last);
        }
        expect(kemajuan.putaranHariIni, 1);
        await tombol('Cukup untuk hari ini');
        expect(find.byType(LayarBeranda), findsOneWidget);
      }

      for (final sesi in tahap.sesi.map((s) => s.sesi!)) {
        await buka();
        expect(find.byType(LayarBeranda), findsOneWidget);
        expect(isi.jalur.sekarang(kemajuan), sesi);
        await tombol('Mulai sesi');
        if (sesi is Penutup) {
          await kerjakan<LayarTahapSelesai>();
          break;
        }
        final p = sesi.pelajaran.single;
        await belajar(p, bacaJson('data/pelajaran/${p.id}.json'));
        expect(find.byType(LayarBeranda), findsOneWidget);
        await ulangiSemua();
        expect(find.text('Mulai ulangan'), findsNothing);
        // Hari ini tinggal latihan. Sesi berikutnya terbuka besok.
        expect(find.text('Sesi hari ini selesai'), findsOneWidget);
        expect(find.text('Terbuka besok'), findsOneWidget);
        expect(find.text('Mulai sesi'), findsNothing);
        await tombol('Latihan lagi');
        await putaran();
        hari = hari.add(const Duration(days: 1));
      }

      expect(tahap.sudahSelesai(kemajuan), isTrue);
      await tombol('Buka Tahap 2');
      expect(find.byType(LayarJalur), findsOneWidget);
      final lanjut = isi.jalur.sekarang(kemajuan);
      expect(isi.jalur.tahap[1].sesi.map((s) => s.sesi), contains(lanjut));
      expect(find.text('Terbuka besok'), findsOneWidget);
      await buka();
      await ulangiSemua();
      hari = hari.add(const Duration(days: 1));
      await buka();
      await tombol('Mulai sesi');
      expect(find.text(lanjut.pelajaran.first.judul), findsOneWidget);
    });
  }
}
