import 'package:flutter/material.dart';
import '../widgets/zekr_card.dart';
import '../data/wake_athkar_data.dart';

class WakeAthkarPage extends StatefulWidget {
  const WakeAthkarPage({super.key});

  @override
  State<WakeAthkarPage> createState() => _WakeAthkarPageState();
}

class _WakeAthkarPageState extends State<WakeAthkarPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('أذكار الاستيقاظ'), centerTitle: true),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: wakeAthkar.length,
        itemBuilder: (context, index) {
          return ZekrCard(
            zekr: wakeAthkar[index]['zekr'],
            remaining: wakeAthkar[index]['remaining'],

            onTap: () {
              if (wakeAthkar[index]['remaining'] > 0) {
                setState(() {
                  wakeAthkar[index]['remaining']--;
                });
              }
            },
          );
        },
      ),
    );
  }
}
