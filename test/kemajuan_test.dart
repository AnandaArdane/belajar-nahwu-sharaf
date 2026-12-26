import 'dart:convert';

import 'package:belajar_nahwu_sharaf/data/kemajuan.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  setUp(
    () => SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty(),
  );

  Future<String?> isi(String kunci) =>
      SharedPreferencesAsync().getString(kunci);

  test('kosong saat pertama dibuka', () async {
    final kemajuan = await Kemajuan.buka();
    expect(kemajuan.sudahLulus('2.2'), isFalse);
    expect(kemajuan.pelajaran('2.2').latihan, isNull);
    expect(kemajuan.pelajaran('2.2').keliru, isEmpty);
  });

  test('lulus dan hasil latihan terbaca lagi setelah dibuka ulang', () async {
    final awal = await Kemajuan.buka();
    var kabar = 0;
    awal.addListener(() => kabar++);
    await awal.catatLulus('2.2');
    await awal.catatLatihan('2.2', {'ketuk-1', 'buru-3'});
    expect(kabar, 2);

    final lagi = await Kemajuan.buka();
    expect(lagi.sudahLulus('2.2'), isTrue);
    expect(lagi.sudahLulus('2.3'), isFalse);
    expect(lagi.pelajaran('2.2').latihan, awal.pelajaran('2.2').latihan);
    expect(lagi.pelajaran('2.2').keliru, {'ketuk-1', 'buru-3'});
  });

  test('mengulang pelajaran tidak mengganti waktu lulus', () async {
    const teks =
        '{"format":1,"pelajaran":{"2.2":{"lulus":"2026-12-25T07:00:00.000Z"}}}';
    await SharedPreferencesAsync().setString('kemajuan', teks);
    final kemajuan = await Kemajuan.buka();
    await kemajuan.catatLulus('2.2');
    expect(kemajuan.pelajaran('2.2').lulus, DateTime.utc(2026, 12, 25, 7));
    expect(await isi('kemajuan'), teks);
  });

  test('hari belajar dicatat menurut tanggal di ponsel', () async {
    var jam = DateTime(2026, 12, 25, 23, 50);
    final awal = await Kemajuan.buka(null, () => jam);
    await awal.catatLulus('2.2');
    jam = DateTime(2026, 12, 27, 0, 10);
    await awal.catatLatihan('2.3', {});

    final lagi = await Kemajuan.buka();
    expect(
      [
        for (var h = 24; h <= 27; h++)
          lagi.belajarPada(DateTime(2026, 12, h, 12)),
      ],
      [false, true, false, true],
    );
  });

  test('hari libur yang baru tidak mengubah hari yang sudah lewat', () async {
    var hari = DateTime(2026, 12, 26, 20); // Sabtu
    final kemajuan = await Kemajuan.buka(null, () => hari);
    final jumat = DateTime(2026, 12, 25);
    expect(kemajuan.liburPada(hari), DateTime.friday);
    await kemajuan.gantiLibur(DateTime.monday);
    // Yang dipilih terakhir di hari yang sama yang berlaku.
    await kemajuan.gantiLibur(DateTime.sunday);
    expect(kemajuan.liburPada(jumat), DateTime.friday);
    expect(kemajuan.liburPada(DateTime(2026, 12, 26)), DateTime.sunday);
    expect(kemajuan.liburPada(DateTime(2026, 12, 27)), DateTime.sunday);

    hari = DateTime(2026, 12, 29);
    await kemajuan.gantiLibur(null);
    final lagi = await Kemajuan.buka(null, () => hari);
    expect(lagi.liburPada(jumat), DateTime.friday);
    expect(lagi.liburPada(DateTime(2026, 12, 27)), DateTime.sunday);
    expect(lagi.liburPada(hari), isNull);
    expect(lagi.belajarPada(hari), isFalse);
  });

  test('latihan yang diulang menyimpan hasil terakhir', () async {
    final kemajuan = await Kemajuan.buka();
    await kemajuan.catatLatihan('2.2', {'ketuk-1'});
    await kemajuan.catatLatihan('2.2', {});
    expect((await Kemajuan.buka()).pelajaran('2.2').keliru, isEmpty);
  });

  test('pelajaran dan bidang yang belum dikenal tidak hilang', () async {
    await SharedPreferencesAsync().setString(
      'kemajuan',
      '{"format":1,"pelajaran":{"9.9":{"lulus":"2026-12-25T07:00:00.000Z",'
          '"baru":1}}}',
    );
    final kemajuan = await Kemajuan.buka();
    await kemajuan.catatLatihan('9.9', {});
    await kemajuan.catatLulus('2.2');
    final Map pelajaran = jsonDecode((await isi('kemajuan'))!)['pelajaran'];
    expect(pelajaran.keys, ['9.9', '2.2']);
    expect(pelajaran['9.9']['baru'], 1);
    expect(kemajuan.sudahLulus('9.9'), isTrue);
  });

  for (final rusak in [
    'bukan json',
    '{"format":2,"pelajaran":{}}',
    '{"format":1}',
    '{"format":1,"pelajaran":{"2.2":true}}',
    '{"format":1,"pelajaran":{"2.2":{"lulus":"kemarin"}}}',
    '{"format":1,"pelajaran":{"2.2":{"latihan":{"keliru":[1]}}}}',
    '{"format":1,"pelajaran":{},"ulang":{"kata:kitab":{"tingkat":0}}}',
  ]) {
    test('simpanan yang tidak terbaca disisihkan: $rusak', () async {
      await SharedPreferencesAsync().setString('kemajuan', rusak);
      final kemajuan = await Kemajuan.buka();
      expect(kemajuan.sudahLulus('2.2'), isFalse);
      await kemajuan.catatLulus('2.2');
      expect(await isi('kemajuan-rusak'), rusak);
      expect((await Kemajuan.buka()).sudahLulus('2.2'), isTrue);
    });
  }

  test('putaran dan ulangan dihitung per hari', () async {
    var jam = DateTime(2026, 12, 23, 9);
    Future<Kemajuan> buka() => Kemajuan.buka(null, () => jam);
    final awal = await buka();
    expect((awal.putaranHariIni, awal.ulanganHariIni), (0, false));
    await awal.catatPutaranSelesai();
    await awal.catatUlanganSelesai();
    await awal.catatPutaranSelesai();
    final lagi = await buka();
    expect((lagi.putaranHariIni, lagi.ulanganHariIni), (2, true));
    expect(lagi.belajarPada(jam), isTrue);
    jam = DateTime(2026, 12, 24);
    expect((lagi.putaranHariIni, lagi.ulanganHariIni), (0, false));
  });

  test('soal di putaran dicatat tanpa menunda ulangannya', () async {
    var jam = DateTime(2026, 12, 23, 9);
    final kemajuan = await Kemajuan.buka(null, () => jam);
    await kemajuan.catatJawabanPutaran('soal:1.1/a', benar: true);
    expect(kemajuan.pernahKeliru('soal:1.1/a'), isFalse);
    await kemajuan.catatJawabanPutaran('soal:1.1/a', benar: false);
    final tempo = kemajuan.jadwalUlang({}).bahan['soal:1.1/a']!.tempo;
    jam = jam.add(const Duration(days: 1));
    await kemajuan.catatJawabanPutaran('soal:1.1/a', benar: true);
    final lagi = await Kemajuan.buka(null, () => jam);
    expect(lagi.jadwalUlang({}).bahan['soal:1.1/a']!.tempo, tempo);
    expect(
      lagi.terakhirMuncul('soal:1.1/a'),
      jam.millisecondsSinceEpoch ~/ 1000,
    );
  });

  test('materi baru hanya dari yang pertama kali', () async {
    var jam = DateTime(2026, 12, 23, 9);
    final kemajuan = await Kemajuan.buka(null, () => jam);
    expect(kemajuan.adaMateriBaru, isFalse);
    await kemajuan.catatLatihan('tahap-1', {});
    expect(kemajuan.adaMateriBaru, isTrue);
    jam = jam.add(const Duration(days: 1));
    await kemajuan.catatLatihan('tahap-1', {});
    expect(kemajuan.adaMateriBaru, isFalse);
    await kemajuan.catatLatihan('1.1', {});
    expect(kemajuan.adaMateriBaru, isFalse);
    await kemajuan.catatLulus('1.2');
    expect(kemajuan.adaMateriBaru, isTrue);
  });
}
