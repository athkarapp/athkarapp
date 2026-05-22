import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/audio_service.dart';

class RecitationPage extends StatefulWidget {
  const RecitationPage({super.key});

  @override
  State<RecitationPage> createState() => _RecitationPageState();
}

class _RecitationPageState extends State<RecitationPage> {
  final audioService = AudioService();

  List surahs = [];

  String currentSurah = '';

  bool isPlaying = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      loadSurahs();
    });
    loadSurahs();

    audioService.player.onPlayerComplete.listen((event) async {
      int currentIndex = surahs.indexWhere((s) => s['name'] == currentSurah);

      if (currentIndex != -1 && currentIndex < surahs.length - 1) {
        final nextSurah = surahs[currentIndex + 1];

        await playSurah(nextSurah['number'], nextSurah['name']);
      } else {
        setState(() {
          isPlaying = false;
        });
      }
    });
  }

  Future<void> loadSurahs() async {
    String data = await rootBundle.loadString('assets/quran/full_quran.json');

    final quran = json.decode(data);

    setState(() {
      surahs = quran;
    });
  }

  Future<void> playSurah(int number, String name) async {
    String url =
        'https://server8.mp3quran.net/afs/${number.toString().padLeft(3, '0')}.mp3';

    await audioService.playSurah(url: url, surahName: name);

    setState(() {
      currentSurah = name;
      isPlaying = true;
    });
  }

  Future<void> pauseSurah() async {
    await audioService.pause();

    setState(() {
      isPlaying = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('التلاوة'), centerTitle: true),
      body: Column(
        children: [
          if (currentSurah.isNotEmpty)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.teal,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  const Text(
                    'يتم الآن تشغيل',
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    currentSurah,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  IconButton(
                    onPressed: () async {
                      if (isPlaying) {
                        await pauseSurah();
                      } else {
                        int currentIndex = surahs.indexWhere(
                          (s) => s['name'] == currentSurah,
                        );

                        if (currentIndex != -1) {
                          await playSurah(
                            surahs[currentIndex]['number'],
                            surahs[currentIndex]['name'],
                          );
                        }
                      }
                    },
                    icon: Icon(
                      isPlaying ? Icons.pause_circle : Icons.play_circle,
                      size: 50,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),

          Expanded(
            child: ListView.builder(
              itemCount: surahs.length,
              itemBuilder: (context, index) {
                final surah = surahs[index];

                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.teal.withValues(alpha: 0.2),
                    child: Text('${index + 1}'),
                  ),
                  title: Text(
                    surah['name'],
                    textAlign: TextAlign.right,
                    style: const TextStyle(fontSize: 24),
                  ),
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.play_circle_fill,
                      color: Colors.teal,
                      size: 35,
                    ),
                    onPressed: () {
                      playSurah(index + 1, surah['name']);
                    },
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
