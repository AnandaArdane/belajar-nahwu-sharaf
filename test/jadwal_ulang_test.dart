import 'dart:convert';

import 'package:belajar_nahwu_sharaf/data/jadwal_ulang.dart';
import 'package:belajar_nahwu_sharaf/data/kemajuan.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'materi_uji.dart';

void main() {
  final hari = DateTime.utc(2026, 12, 25);
  DateTime setelah(int n) => hari.add(Duration(days: n));

  group('satu bahan', () {
    test('yang selalu diingat muncul dengan jeda yang makin panjang', () {
      var u = Ulangan.besok(hari);
      var kini = hari;
      final jeda = <int>[];
      for (var i = 0; i < 8; i++) {
        jeda.add(u.sisa(kini));
        kini = u.tempo;
        u = u.jawab(benar: true, hari: kini);
      }
      expect(jeda, [1, 3, 7, 14, 30, 60, 60, 60]);
    });

    test('yang keliru muncul besok dan jedanya mulai dari awal', () {
      final u = Ulangan(3, hari).jawab(benar: false, hari: hari);
      expect(u.sisa(hari), 1);
      expect(u.jawab(benar: true, hari: setelah(1)).sisa(setelah(1)), 3);
    });

    test('dibetulkan di ulangan yang sama tetap muncul besok', () {
      final u = Ulangan(
        3,
        hari,
      ).jawab(benar: false, hari: hari).jawab(benar: true, hari: hari);
      expect((u.tingkat, u.tempo), (0, setelah(1)));
    });

    test('jawaban benar yang tercatat dua kali hanya naik sekali', () {
      final u = Ulangan(
        0,
        hari,
      ).jawab(benar: true, hari: hari).jawab(benar: true, hari: hari);
      expect((u.tingkat, u.tempo), (1, setelah(3)));
    });

    test('yang terlambat dihitung dari hari dijawab', () {
      final u = Ulangan(1, setelah(-10));
      expect(u.sisa(hari), -10);
      expect(u.jawab(benar: true, hari: hari).tempo, setelah(7));
    });

    test('tanggal ponsel yang pernah terlalu maju tidak menghilangkannya', () {
      expect(Ulangan(2, setelah(400)).sisa(hari), 0);
      // Pindah zona waktu menggeser paling banyak satu hari.
      expect(Ulangan(2, setelah(8)).sisa(hari), 8);
    });

    test('tingkat di luar daftar jeda tetap terbaca', () {
      expect(Ulangan(99, hari).tingkat, jedaUlang.length - 1);
      expect(Ulangan(-1, hari).tingkat, 0);
    });
  });

  test('hari berganti di tengah malam menurut jam ponsel', () {
    expect(tanggal(DateTime(2026, 12, 25)), hari);
    expect(tanggal(DateTime(2026, 12, 25, 23, 59)), hari);
    expect(tanggal(DateTime(2026, 12, 26)), setelah(1));
    expect(tanggal(DateTime(2026, 12, 25, 23, 59).toUtc()), hari);
  });

  test('yang jatuh tempo dan yang berikutnya terpisah dan berurutan', () {
    final jadwal = JadwalUlang(hari, {
      'lama': Ulangan(3, setelah(-9)),
      'tujuh': Ulangan(2, setelah(7)),
      'baru-b': Ulangan(0, hari),
      'besok': Ulangan(0, setelah(1)),
      'baru-a': Ulangan(0, hari),
      'tiga': Ulangan(1, setelah(3)),
      'terlewat': Ulangan(0, setelah(-2)),
      'besok-juga': Ulangan(1, setelah(1)),
    });
    expect(jadwal.jatuhTempo, ['terlewat', 'baru-a', 'baru-b', 'lama']);
    expect(jadwal.berikutnya.keys, [1, 3, 7]);
    expect(jadwal.berikutnya, {
      1: ['besok', 'besok-juga'],
      3: ['tiga'],
      7: ['tujuh'],
    });
  });

  group('di kemajuan', () {
    late DateTime jam;
    const kosakata = {'kitab': '1.1', 'qalb': '1.1', 'min': '1.2'};

    setUp(() {
      jam = DateTime(2026, 12, 25, 20);
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
    });

    Future<Kemajuan> buka() => Kemajuan.buka(null, () => jam);

    test('kata masuk sehari setelah pelajarannya lulus', () async {
      final kemajuan = await buka();
      expect(kemajuan.jadwalUlang(kosakata).bahan, isEmpty);
      await kemajuan.catatLulus('1.1');
      expect(kemajuan.jadwalUlang(kosakata).jatuhTempo, isEmpty);
      expect(kemajuan.jadwalUlang(kosakata).berikutnya, {
        1: ['kata:kitab', 'kata:qalb'],
      });
      jam = DateTime(2026, 12, 26, 5);
      expect(kemajuan.jadwalUlang(kosakata).jatuhTempo, [
        'kata:kitab',
        'kata:qalb',
      ]);
    });

    test('kata yang ditambahkan ke pelajaran lama ikut diulang', () async {
      final kemajuan = await buka();
      await kemajuan.catatLulus('1.1');
      jam = DateTime(2027, 3, 1);
      final jadwal = kemajuan.jadwalUlang({...kosakata, 'baru': '1.1'});
      expect(jadwal.jatuhTempo, contains('kata:baru'));
    });

    test('soal latihan yang keliru muncul besok', () async {
      final kemajuan = await buka();
      await kemajuan.catatLatihan('2.3', {'ketuk-1'});
      expect(kemajuan.jadwalUlang(kosakata).berikutnya, {
        1: ['soal:2.3/ketuk-1'],
      });
    });

    test('kata latihan yang keliru memakai jadwal katanya sendiri', () async {
      final kemajuan = await buka();
      await kemajuan.catatLulus('1.1');
      jam = DateTime(2026, 12, 26);
      final jadwal = kemajuan.jadwalUlang(kosakata);
      await kemajuan.catatUlang(jadwal, 'kata:kitab', benar: true);
      await kemajuan.catatUlang(jadwal, 'kata:qalb', benar: true);
      await kemajuan.catatLatihan('1.1', {idUlangKata('qalb')});
      expect(kemajuan.jadwalUlang(kosakata).berikutnya, {
        1: ['kata:qalb'],
        3: ['kata:kitab'],
      });
    });

    test('hasil ulangan terbaca lagi setelah aplikasi dibuka ulang', () async {
      final awal = await buka();
      await awal.catatLulus('1.1');
      jam = DateTime(2026, 12, 26, 9);
      final jadwal = awal.jadwalUlang(kosakata);
      await awal.catatUlang(jadwal, 'kata:kitab', benar: true);
      await awal.catatUlang(jadwal, 'kata:qalb', benar: false);
      // Dijawab lagi di akhir antrean, dari jadwal yang sama.
      await awal.catatUlang(jadwal, 'kata:qalb', benar: true);

      final lagi = await buka();
      expect(lagi.sudahLulus('1.1'), isTrue);
      expect(lagi.jadwalUlang(kosakata).jatuhTempo, isEmpty);
      expect(lagi.jadwalUlang(kosakata).berikutnya, {
        1: ['kata:qalb'],
        3: ['kata:kitab'],
      });
    });

    test('jadwal tidak hilang saat pelajaran lain dicatat', () async {
      final simpanan = SharedPreferencesAsync();
      await simpanan.setString(
        'kemajuan',
        '{"format":1,"pelajaran":{},"ulang":'
            '{"kata:lama":{"tingkat":2,"tempo":"2026-12-30","baru":1}}}',
      );
      await (await buka()).catatLulus('2.2');
      final Map isi = jsonDecode((await simpanan.getString('kemajuan'))!);
      expect(isi['ulang'], {
        'kata:lama': {'tingkat': 2, 'tempo': '2026-12-30', 'baru': 1},
      });
    });

    test('memakai pelajaran kosakata dari berkas data', () async {
      final kemajuan = await buka();
      await kemajuan.catatLulus('1.1');
      jam = DateTime(2026, 12, 26);
      final jadwal = kemajuan.jadwalUlang(materiUji().pelajaranKosakata);
      expect(jadwal.jatuhTempo, contains('kata:kitab'));
      expect(jadwal.jatuhTempo, isNot(contains('kata:min')));
    });
  });
}
