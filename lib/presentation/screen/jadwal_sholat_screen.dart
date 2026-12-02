import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:bittaqwa_almer/presentation/screen/search_location_screen.dart';
import 'package:bittaqwa_almer/presentation/widget/time.dart';
import 'package:bittaqwa_almer/service/jadwal_sholat_service.dart';
 
class JadwalSholatScreen extends StatefulWidget {
  const JadwalSholatScreen({super.key});
 
  @override
  State<JadwalSholatScreen> createState() => _JadwalSholatScreenState();
}
 
class _JadwalSholatScreenState extends State<JadwalSholatScreen> {
  Lokasi? _lokasiAktif;
 
  Map<String, String>? _jadwalSholat;
 
  bool _isLoading = true;
 
  String? _errorMessage;
 
  int _requestId = 0;
 
  @override
  void initState() {
    super.initState();
 
    // Otomatis mengambil lokasi saat halaman dibuka
    _ambilLokasiSaatIni();
  }
 
  // ==========================================
  // 1. MENGAMBIL LOKASI GPS
  // ==========================================
 
  Future<void> _ambilLokasiSaatIni() async {
    final requestId = ++_requestId;
 
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _jadwalSholat = null;
    });
 
    try {
      // Mengecek apakah GPS aktif
      final bool gpsAktif = await Geolocator.isLocationServiceEnabled();
 
      if (!gpsAktif) {
        throw Exception('GPS tidak aktif. Silakan aktifkan lokasi.');
      }
 
      // Mengecek izin lokasi
      LocationPermission permission = await Geolocator.checkPermission();
 
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
 
      if (permission == LocationPermission.denied) {
        throw Exception('Izin lokasi ditolak. Silakan izinkan akses lokasi.');
      }
 
      if (permission == LocationPermission.deniedForever) {
        throw Exception(
          'Izin lokasi ditolak permanen. '
          'Aktifkan melalui pengaturan aplikasi.',
        );
      }
 
      // Mengambil koordinat GPS
      final Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
 
      // Membuat objek lokasi dari GPS
      // Tidak menggunakan geocoding
      final lokasi = Lokasi(
        nama: 'Lokasi Saat Ini',
        latitude: position.latitude,
        longitude: position.longitude,
      );
 
      // Memperbarui jadwal sesuai GPS
      await _updateJadwal(lokasi, requestId: requestId);
    } catch (e) {
      debugPrint('Error mengambil lokasi GPS: $e');
 
      if (!mounted || requestId != _requestId) {
        return;
      }
 
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }
 
  // ==========================================
  // 2. MENGAMBIL JADWAL SHOLAT DARI API
  // ==========================================
 
  Future<void> _updateJadwal(Lokasi lokasi, {int? requestId}) async {
    final currentId = requestId ?? ++_requestId;
 
    if (!mounted || currentId != _requestId) {
      return;
    }
 
    setState(() {
      _lokasiAktif = lokasi;
      _jadwalSholat = null;
      _isLoading = true;
      _errorMessage = null;
    });
 
    try {
      final hasil = await JadwalSholatService.ambilJadwal(lokasi);
 
      if (!mounted || currentId != _requestId) {
        return;
      }
 
      setState(() {
        _jadwalSholat = hasil;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error mengambil jadwal sholat: $e');
 
      if (!mounted || currentId != _requestId) {
        return;
      }
 
      setState(() {
        _isLoading = false;
        _errorMessage =
            'Gagal mengambil jadwal sholat. '
            'Periksa koneksi internet lalu coba lagi.';
      });
    }
  }
 
  // ==========================================
  // 3. MEMBUKA HALAMAN SEARCH LOCATION
  // ==========================================
 
  Future<void> _bukaSearchLocation() async {
    final Lokasi? lokasi = await Navigator.push<Lokasi>(
      context,
      MaterialPageRoute(builder: (context) => const SearchLocationScreen()),
    );
 
    if (!mounted || lokasi == null) {
      return;
    }
 
    // Jadwal berubah sesuai lokasi yang dipilih
    await _updateJadwal(lokasi);
  }
 
  // ==========================================
  // 4. WIDGET WAKTU SHOLAT
  // ==========================================
 
  Widget _buildTime(String pray, String key) {
    return Time(
      pray: pray,
      time: _jadwalSholat?[key] ?? 'N/A',
      image: 'assets/images/img_clock.png',
    );
  }
 
  // Garis pemisah antar jadwal
  Widget _buildDivider() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 16),
      child: Divider(color: Color(0xffC5E6DB), thickness: 2, height: 2),
    );
  }
 
  // ==========================================
  // 5. MENAMPILKAN JADWAL SHOLAT
  // ==========================================
 
  Widget _buildJadwal() {
    // Tampilan loading
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    }
 
    // Tampilan jika terjadi error
    if (_errorMessage != null) {
      return Column(
        children: [
          const Icon(Icons.error_outline, color: Colors.red, size: 40),
 
          const SizedBox(height: 12),
 
          Text(
            _errorMessage!,
            textAlign: TextAlign.center,
            style: const TextStyle(fontFamily: 'PoppinsRegular', fontSize: 13),
          ),
 
          const SizedBox(height: 16),
 
          ElevatedButton(
            onPressed: _lokasiAktif == null
                ? _ambilLokasiSaatIni
                : () => _updateJadwal(_lokasiAktif!),
            child: const Text('Coba Lagi'),
          ),
        ],
      );
    }
 
    // Tampilan jadwal sholat
    return Column(
      children: [
        _buildTime('Subuh', 'subuh'),
 
        _buildDivider(),
 
        _buildTime('Dzuhur', 'dzuhur'),
 
        _buildDivider(),
 
        _buildTime('Ashar', 'ashar'),
 
        _buildDivider(),
 
        _buildTime('Maghrib', 'maghrib'),
 
        _buildDivider(),
 
        _buildTime('Isya', 'isya'),
      ],
    );
  }
 
  // ==========================================
  // 6. TAMPILAN UTAMA JADWAL SHOLAT
  // ==========================================
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // APPBAR
      appBar: AppBar(
        backgroundColor: Colors.orange,
 
        title: Text(
          'Jadwal Sholat',
          style: TextStyle(
            color: Colors.white,
            fontFamily: 'PoppinsMedium',
          ),
        ),
 
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_outlined,
            color: Colors.white,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
 
      // BODY
      body: Container(
        color: Colors.blue[50],
 
        child: Stack(
          children: [
            // Background header
            Image.asset(
              'assets/images/bg_header_jadwal_sholat.png',
              width: double.infinity,
              fit: BoxFit.cover,
            ),
 
            SafeArea(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 48),
 
                    // TANGGAL HARI INI
                    Text(
                      DateFormat(
                        'EEEE, d MMMM yyyy',
                        'id_ID',
                      ).format(DateTime.now()),
 
                      textAlign: TextAlign.center,
 
                      style: TextStyle(
                        fontSize: 22,
                        fontFamily: 'PoppinsSemiBold',
                        color: Colors.white,
                      ),
                    ),
 
                    const SizedBox(height: 20),
 
                    // SEARCH LOCATION DAN GPS
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
 
                      child: Row(
                        children: [
                          // TOMBOL SEARCH LOCATION
                          Expanded(
                            child: InkWell(
                              onTap: _bukaSearchLocation,
 
                              borderRadius: BorderRadius.circular(12),
 
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 14,
                                ),
 
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                ),
 
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.search,
                                      color: Colors.orange,
                                    ),
 
                                    const SizedBox(width: 8),
 
                                    Expanded(
                                      child: Text(
                                        _lokasiAktif?.nama ?? 'Cari lokasi...',
 
                                        maxLines: 1,
 
                                        overflow: TextOverflow.ellipsis,
 
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontFamily: 'PoppinsRegular',
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
 
                          const SizedBox(width: 8),
 
                          // TOMBOL GPS LOKASI SAAT INI
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
 
                            child: IconButton(
                              tooltip: 'Lokasi Saat Ini',
 
                              icon: Icon(
                                Icons.my_location,
                                color: Colors.orange,
                              ),
 
                              onPressed: _ambilLokasiSaatIni,
                            ),
                          ),
                        ],
                      ),
                    ),
 
                    const SizedBox(height: 32),
 
                    // CARD JADWAL SHOLAT
                    Container(
                      width: double.infinity,
 
                      margin: const EdgeInsets.symmetric(horizontal: 24),
 
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 24,
                      ),
 
                      decoration: BoxDecoration(
                        color: Colors.white,
 
                        borderRadius: BorderRadius.circular(12),
                      ),
 
                      child: _buildJadwal(),
                    ),
 
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

