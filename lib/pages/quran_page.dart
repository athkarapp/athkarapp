import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';

class QuranPage extends StatefulWidget {
  const QuranPage({super.key});

  @override
  State<QuranPage> createState() => _QuranPageState();
}

class _QuranPageState extends State<QuranPage> {
  final PageController controller = PageController();

  Future<void> openLastSurah() async {
    final prefs = await SharedPreferences.getInstance();

    final lastSurah = prefs.getString('last_surah');

    if (lastSurah != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('آخر سورة: $lastSurah')));
    }
  }

  Future<void> loadLastPage() async {
    final prefs = await SharedPreferences.getInstance();

    final lastPage = prefs.getInt('last_page') ?? 0;

    controller.jumpToPage(lastPage);
  }

  Future<void> saveLastPage(int page) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt('last_page', page);
  }

  @override
  void initState() {
    super.initState();

    openLastSurah();
    loadLastPage();

    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

    controller.dispose();

    super.dispose();
  }

  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F1E8),

      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(0),
        child: AppBar(backgroundColor: const Color(0xFFF5F1E8), elevation: 0),
      ),
      body: PageView.builder(
        controller: controller,

        onPageChanged: (index) {
          saveLastPage(index);
        },
        reverse: true,
        itemCount: 604,

        itemBuilder: (context, index) {
          final pageNumber = index + 1;

          return Center(
            child: InteractiveViewer(
              minScale: 1,
              maxScale: 8,
              child: Image.asset(
                'assets/quran_pages/$pageNumber.png',
                fit: BoxFit.contain,
                height: MediaQuery.of(context).size.height,
              ),
            ),
          );
        },
      ),
    );
  }
}
