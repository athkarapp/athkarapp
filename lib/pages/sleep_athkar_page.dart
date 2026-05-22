import 'package:flutter/material.dart';
import '../widgets/zekr_card.dart';
import '../data/sleep_athkar_data.dart';

class SleepAthkarPage extends StatefulWidget {
  const SleepAthkarPage({super.key});

  @override
  State<SleepAthkarPage> createState() => _SleepAthkarPageState();
}

class _SleepAthkarPageState extends State<SleepAthkarPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('أذكار النوم'), centerTitle: true),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: sleepAthkar.length,
        itemBuilder: (context, index) {
          return ZekrCard(
            zekr: sleepAthkar[index]['zekr'],
            remaining: sleepAthkar[index]['remaining'],

            onTap: () {
              if (sleepAthkar[index]['remaining'] > 0) {
                setState(() {
                  sleepAthkar[index]['remaining']--;
                });
              }
            },
          );
        },
      ),
    );
  }
}
