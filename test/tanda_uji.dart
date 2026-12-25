import 'package:belajar_nahwu_sharaf/data/tanda.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

/// Daftar tanda untuk tes. Kosong lagi setiap kali [siapkanTanda] dipanggil.
late DaftarTanda tandaUji;

Penanda get penandaUji => Penanda(tandaUji, const AsalSoal('uji', 'Uji'));

Future<void> siapkanTanda() async {
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty();
  tandaUji = await DaftarTanda.buka();
}
