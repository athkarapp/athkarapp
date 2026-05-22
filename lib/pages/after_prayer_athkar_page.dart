import 'package:flutter/material.dart';

class AfterPrayerAthkarPage extends StatelessWidget {
  const AfterPrayerAthkarPage({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> athkar = [
      {
        'zekr': '''
أستغفر الله
''',
        'count': 3,
      },
      {
        'zekr': '''
اللهم أنت السلام ومنك السلام تباركت يا ذا الجلال والإكرام
''',
        'count': 1,
      },
      {
        'zekr': '''
لا إله إلا الله وحده لا شريك له، له الملك وله الحمد وهو على كل شيء قدير، اللهم لا مانع لما أعطيت، ولا معطي لما منعت، ولا ينفع ذا الجد منك الجد
''',
        'count': 1,
      },
      {
        'zekr': '''
لا إله إلا الله وحده لا شريك له، له الملك وله الحمد وهو على كل شيء قدير، لا حول ولا قوة إلا بالله، لا إله إلا الله، ولا نعبد إلا إياه، له النعمة وله الفضل وله الثناء الحسن، لا إله إلا الله مخلصين له الدين ولو كره الكافرون
''',
        'count': 1,
      },
      {
        'zekr': '''
سبحان الله
''',
        'count': 33,
      },
      {
        'zekr': '''
الحمد لله
''',
        'count': 33,
      },
      {
        'zekr': '''
الله أكبر
''',
        'count': 33,
      },
      {
        'zekr': '''
لا إله إلا الله وحده لا شريك له، له الملك وله الحمد وهو على كل شيء قدير
''',
        'count': 1,
      },
      {
        'zekr': '''
اللهم أعني على ذكرك وشكرك وحسن عبادتك
''',
        'count': 1,
      },
      {
        'zekr': '''
قراءة آية الكرسي
''',
        'count': 1,
      },
      {
        'zekr': '''
قراءة سورة الإخلاص
''',
        'count': 3,
      },
      {
        'zekr': '''
قراءة سورة الفلق
''',
        'count': 3,
      },
      {
        'zekr': '''
قراءة سورة الناس
''',
        'count': 3,
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('أذكار بعد الصلاة'),
        centerTitle: true,
      ),
      body: ListView.builder(
        itemCount: athkar.length,
        itemBuilder: (context, index) {
          return Card(
            margin: const EdgeInsets.all(12),
            elevation: 5,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  Text(
                    athkar[index]['zekr'],
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 22,
                      height: 1.9,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'التكرار: ${athkar[index]['count']}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}