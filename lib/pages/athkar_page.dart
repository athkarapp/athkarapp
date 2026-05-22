import 'package:flutter/material.dart';
import '../widgets/zekr_card.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:vibration/vibration.dart';

class AthkarPage extends StatefulWidget {
  final String title;
  final List<Map<String, dynamic>> athkar;

  const AthkarPage({super.key, required this.title, required this.athkar});

  @override
  State<AthkarPage> createState() => _AthkarPageState();
}

class _AthkarPageState extends State<AthkarPage> {
  late List<Map<String, dynamic>> athkarList;

  final AudioPlayer player = AudioPlayer();

  @override
  void initState() {
    super.initState();

    athkarList = widget.athkar
        .map((e) => {'zekr': e['zekr'], 'remaining': e['remaining']})
        .toList();
  }

  Future<void> decreaseCount(int index) async {
    if (athkarList[index]['remaining'] > 0) {
      setState(() {
        athkarList[index]['remaining']--;
      });

      if (athkarList[index]['remaining'] == 0) {
        if (await Vibration.hasVibrator() ?? false) {
          Vibration.vibrate(duration: 100);
        }

        await player.play(AssetSource('sounds/done.mp3'));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title), centerTitle: true),

      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: athkarList.length,

        itemBuilder: (context, index) {
          return ZekrCard(
            zekr: athkarList[index]['zekr'],
            remaining: athkarList[index]['remaining'],
            onTap: () => decreaseCount(index),
          );
        },
      ),
    );
  }
}
