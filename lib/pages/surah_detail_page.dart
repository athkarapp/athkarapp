import '../services/audio_service.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SurahDetailPage extends StatefulWidget {
  final int surahNumber;
  final String surahName;

  const SurahDetailPage({
    super.key,
    required this.surahNumber,
    required this.surahName,
  });

  @override
  State<SurahDetailPage> createState() => _SurahDetailPageState();
}

class _SurahDetailPageState extends State<SurahDetailPage> {
  final audioService = AudioService();

  Future<void> saveLastSurah() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('last_surah', widget.surahName);
  }

  bool isPlaying = false;

  List verses = [];

  Duration currentPosition = Duration.zero;
  Duration totalDuration = Duration.zero;
  Duration savedPosition = Duration.zero;

  @override
  void initState() {
    super.initState();

    saveLastSurah();
    loadSurah();
    loadPosition();
    audioService.player.onDurationChanged.listen((Duration d) {
      setState(() {
        totalDuration = d;
      });
    });

    audioService.player.onPositionChanged.listen((Duration p) {
      setState(() {
        currentPosition = p;
      });

      savePosition(p);
    });

    audioService.player.onPlayerComplete.listen((event) {
      setState(() {
        isPlaying = false;
      });
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> savePosition(Duration position) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt('surah_${widget.surahNumber}', position.inSeconds);
  }

  Future<void> loadPosition() async {
    final prefs = await SharedPreferences.getInstance();

    int seconds = prefs.getInt('surah_${widget.surahNumber}') ?? 0;

    savedPosition = Duration(seconds: seconds);
  }

  Future<void> loadSurah() async {
    String data = await rootBundle.loadString('assets/quran/full_quran.json');

    final quran = json.decode(data);

    setState(() {
      verses = quran[widget.surahNumber - 1]['verses'];
    });

    final prefs = await SharedPreferences.getInstance();

    prefs.setInt('lastSurah', widget.surahNumber);
  }

  Future<void> playAudio() async {
    String url =
        'https://server8.mp3quran.net/afs/${widget.surahNumber.toString().padLeft(3, '0')}.mp3';

    try {
      if (isPlaying) {
        await audioService.pause();

        setState(() {
          isPlaying = false;
        });
      } else {
        await audioService.playSurah(url: url, surahName: widget.surahName);

        setState(() {
          isPlaying = true;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('حدث خطأ أثناء تشغيل الصوت')),
      );
    }
  }

  String formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');

    final minutes = twoDigits(d.inMinutes.remainder(60));
    final seconds = twoDigits(d.inSeconds.remainder(60));

    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5EE),
      appBar: AppBar(title: Text(widget.surahName), centerTitle: true),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: verses.length,
              itemBuilder: (context, index) {
                return Container(
                  child: Text(
                    verses[index]['text'],
                    textAlign: TextAlign.right,
                    style: const TextStyle(fontSize: 28, height: 2.2),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
