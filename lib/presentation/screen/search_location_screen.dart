import 'package:flutter/material.dart';
import 'package:bittaqwa_almer/service/jadwal_sholat_service.dart';
 
class SearchLocationScreen extends StatefulWidget {
  const SearchLocationScreen({super.key});
 
  @override
  State<SearchLocationScreen> createState() =>
      _SearchLocationScreenState();
}
 
class _SearchLocationScreenState
    extends State<SearchLocationScreen> {
 
  final TextEditingController _searchController =
      TextEditingController();
 
  List<Lokasi> _hasilLokasi = [];
  bool _isLoading = false;
  String? _errorMessage;
  int _searchId = 0;
 
  Future<void> _cariLokasi() async {
    if (_isLoading) return;
 
    final keyword = _searchController.text.trim();
 
    if (keyword.length < 3) {
      setState(() {
        _errorMessage = 'Masukkan minimal 3 karakter';
        _hasilLokasi = [];
      });
      return;
    }
 
    final searchId = ++_searchId;
 
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _hasilLokasi = [];
    });
 
    try {
      final hasil =
          await JadwalSholatService.cariLokasi(keyword);
 
      if (!mounted || searchId != _searchId) return;
 
      setState(() {
        _hasilLokasi = hasil;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error mencari lokasi: $e');
 
      if (!mounted || searchId != _searchId) return;
 
      setState(() {
        _errorMessage =
            'Gagal mencari lokasi. Periksa internet.';
        _isLoading = false;
      });
    }
  }
 
  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        title: const Text(
          'Cari Lokasi',
          style: TextStyle(
            fontFamily: 'PoppinsMedium',
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              autofocus: true,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _cariLokasi(),
              decoration: InputDecoration(
                hintText: 'Cari kota atau kabupaten...',
                hintStyle: const TextStyle(
                  fontFamily: 'PoppinsRegular',
                  fontSize: 14,
                ),
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.arrow_forward),
                  onPressed:
                      _isLoading ? null : _cariLokasi,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
 
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator(),
            ),
 
          if (_errorMessage != null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
            ),
 
          if (!_isLoading &&
              _errorMessage == null &&
              _hasilLokasi.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Cari nama kota untuk melihat jadwal sholat.',
                textAlign: TextAlign.center,
              ),
            ),
 
          Expanded(
            child: ListView.separated(
              itemCount: _hasilLokasi.length,
              separatorBuilder: (context, index) =>
                  const Divider(height: 1),
              itemBuilder: (context, index) {
                final lokasi = _hasilLokasi[index];
 
                return ListTile(
                  leading: Icon(
                    Icons.location_on_outlined,
                    color: Colors.orange,
                  ),
                  title: Text(
                    lokasi.nama,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'PoppinsRegular',
                      fontSize: 13,
                    ),
                  ),
                  trailing: const Icon(
                    Icons.chevron_right,
                  ),
                  onTap: () {
                    Navigator.pop(context, lokasi);
                  },
                );
              },
            ),
          ),
 
          const Padding(
            padding: EdgeInsets.all(8),
            child: Text(
              'Location data © OpenStreetMap contributors',
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

