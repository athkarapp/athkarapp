import 'package:audioplayers/audioplayers.dart';

class AudioService {
  static final AudioService instance = AudioService._internal();

  factory AudioService() => instance;

  AudioService._internal();

  final AudioPlayer player = AudioPlayer();

  String currentSurah = '';

  bool isPlaying = false;

  Future<void> playSurah({
    required String url,
    required String surahName,
  }) async {
    if (currentSurah != surahName) {
      await player.stop();

      currentSurah = surahName;
    }

    await player.play(UrlSource(url));

    isPlaying = true;
  }

  Future<void> pause() async {
    await player.pause();

    isPlaying = false;
  }

  Future<void> stop() async {
    await player.stop();

    isPlaying = false;
  }
}
