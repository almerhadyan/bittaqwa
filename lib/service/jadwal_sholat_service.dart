import 'dart:convert';
import 'package:http/http.dart' as http;
 
class Lokasi {
  final String nama;
  final double latitude;
  final double longitude;
 
  const Lokasi({
    required this.nama,
    required this.latitude,
    required this.longitude,
  });
}
 
class JadwalSholatService {
  // Ganti dengan identitas aplikasi dan email pengembang
  // yang valid sebelum menggunakan Nominatim publik.
  static const String userAgent =
      'Bitaqwa/1.0 (contact: EMAIL_PENGEMBANG)';
 
  static Future<List<Lokasi>> cariLokasi(
    String keyword,
  ) async {
    if (keyword.trim().length < 3) {
      return [];
    }
 
    final uri = Uri.https(
      'nominatim.openstreetmap.org',
      '/search',
      {
        'q': keyword.trim(),
        'format': 'json',
        'countrycodes': 'id',
        'limit': '8',
        'addressdetails': '1',
      },
    );
 
    final response = await http.get(
      uri,
      headers: {
        'User-Agent': userAgent,
        'Accept': 'application/json',
      },
    ).timeout(const Duration(seconds: 15));
 
    if (response.statusCode != 200) {
      throw Exception(
        'Gagal mencari lokasi (${response.statusCode})',
      );
    }
 
    final data = jsonDecode(response.body) as List;
 
    return data.map((item) {
      return Lokasi(
        nama: item['display_name'].toString(),
        latitude: double.parse(item['lat'].toString()),
        longitude: double.parse(item['lon'].toString()),
      );
    }).toList();
  }
 
  static Future<Map<String, String>> ambilJadwal(
    Lokasi lokasi,
  ) async {
    final now = DateTime.now();
 
    final tanggal =
        '${now.day.toString().padLeft(2, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.year}';
 
    final uri = Uri.https(
      'api.aladhan.com',
      '/v1/timings/$tanggal',
      {
        'latitude': lokasi.latitude.toString(),
        'longitude': lokasi.longitude.toString(),
        'method': '20',
      },
    );
 
    final response = await http.get(uri).timeout(
      const Duration(seconds: 15),
    );
 
    if (response.statusCode != 200) {
      throw Exception('Gagal mengambil jadwal sholat');
    }
 
    final data = jsonDecode(response.body);
 
    if (data['code'] != 200 ||
        data['data'] == null ||
        data['data']['timings'] == null) {
      throw Exception('Data jadwal sholat tidak tersedia');
    }
 
    final timings = data['data']['timings'];
 
    String ambilWaktu(String key) {
      final value = timings[key]?.toString() ?? '';
      final match =
          RegExp(r'^\d{2}:\d{2}').firstMatch(value);
 
      return match?.group(0) ?? 'N/A';
    }
 
    return {
      'subuh': ambilWaktu('Fajr'),
      'dzuhur': ambilWaktu('Dhuhr'),
      'ashar': ambilWaktu('Asr'),
      'maghrib': ambilWaktu('Maghrib'),
      'isya': ambilWaktu('Isha'),
    };
  }
}
