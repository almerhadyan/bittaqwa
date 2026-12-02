import 'package:flutter/material.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';
 
class DetailVideoKajianScreen extends StatefulWidget {
  final String url;
  final String account;
  final String ustadz;
  final String title;
  final String description;
 
  const DetailVideoKajianScreen({
    super.key,
    required this.url,
    required this.account,
    required this.ustadz,
    required this.title,
    required this.description,
  });
 
  @override
  State<DetailVideoKajianScreen> createState() =>
      _DetailVideoKajianScreenState();
}
 
class _DetailVideoKajianScreenState
    extends State<DetailVideoKajianScreen> {
 
  YoutubePlayerController? _youtubePlayerController;
  String? _videoError;
 
  @override
  void initState() {
    super.initState();
 
    // Mengambil ID video dari URL YouTube
    final videoId =
        YoutubePlayerController.convertUrlToId(widget.url);
 
    // Mengecek apakah URL video valid
    if (videoId == null || videoId.isEmpty) {
      _videoError = 'URL video YouTube tidak valid';
      return;
    }
 
    // Membuat controller video YouTube
    _youtubePlayerController =
        YoutubePlayerController.fromVideoId(
      videoId: videoId,
      autoPlay: false,
      params: const YoutubePlayerParams(
        showControls: true,
        showFullscreenButton: true,
        mute: false,
      ),
    );
  }
 
  @override
  void dispose() {
    // Membersihkan controller ketika halaman ditutup
    _youtubePlayerController?.close();
    super.dispose();
  }
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.orange,
        title: Text(
          widget.title,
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
 
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
 
            // VIDEO YOUTUBE
            if (_videoError != null)
              Container(
                height: 220,
                color: Colors.black,
                alignment: Alignment.center,
                child: Text(
                  _videoError!,
                  style: const TextStyle(
                    color: Colors.white,
                  ),
                ),
              )
            else if (_youtubePlayerController != null)
              YoutubePlayer(
                controller: _youtubePlayerController!,
                aspectRatio: 16 / 9,
              ),
 
            // NAMA AKUN YOUTUBE
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                widget.account,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                  fontFamily: 'PoppinsRegular',
                ),
              ),
            ),
 
            // NAMA USTADZ
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 8.0,
              ),
              child: Text(
                widget.ustadz,
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.black,
                  fontFamily: 'PoppinsMedium',
                ),
              ),
            ),
 
            const SizedBox(height: 8),
 
            // JUDUL KAJIAN
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 8.0,
              ),
              child: Text(
                widget.title,
                style: const TextStyle(
                  fontSize: 18,
                  color: Colors.black,
                  fontFamily: 'PoppinsSemiBold',
                ),
              ),
            ),
 
            const SizedBox(height: 8),
 
            // DESKRIPSI KAJIAN
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                widget.description,
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.black,
                  fontFamily: 'PoppinsRegular',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
