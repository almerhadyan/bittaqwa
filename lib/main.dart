import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:bittaqwa_almer/presentation/screen/dashboard_screen.dart';
import 'package:bittaqwa_almer/presentation/screen/doa_screen.dart';
import 'package:bittaqwa_almer/presentation/screen/zakat_screen.dart';
import 'package:bittaqwa_almer/presentation/screen/video_kajian_screen.dart';
import 'package:bittaqwa_almer/presentation/screen/jadwal_sholat_screen.dart';
 
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
 
  // Inisialisasi format tanggal bahasa Indonesia
  await initializeDateFormatting('id_ID', null);
 
  runApp(const MyApp());
}
 
class MyApp extends StatelessWidget {
  const MyApp({super.key});
 
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Bitaqwa',
      debugShowCheckedModeBanner: false,
 
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
 
      initialRoute: '/',
 
      routes: {
        '/': (context) => const DashboardScreen(),
        'zakat': (context) => const ZakatScreen(),
        'Doa': (context) => const DoaScreen(),
        'vidio kajian': (context) => const VideoKajianScreen(),
        'jadwal sholat': (context) => const JadwalSholatScreen(),
      },
    );
  }
}
