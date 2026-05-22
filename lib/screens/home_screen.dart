import 'package:flutter/material.dart';
import '../pages/athkar_page.dart';
import '../pages/prophets_dua_page.dart';
import '../data/morning_athkar_data.dart';
import '../data/evening_athkar_data.dart';
import '../data/sleep_athkar_data.dart';
import '../data/wake_athkar_data.dart';
import '../pages/after_prayer_athkar_page.dart';
import '../pages/prayer_times_page.dart';
import '../pages/quran_page.dart';
import '../pages/tasbeeh_page.dart';
import 'dart:async';
import 'package:adhan/adhan.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../pages/recitation_page.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  PrayerTimes? prayerTimes;

  Coordinates? coordinates;

  String cityName = 'جاري تحديد الموقع...';

  String nextPrayerName = '';
  String nextPrayerTime = '';
  String remainingTime = '';
  double prayerProgress = 0.0;

  Timer? timer;
  Future<void> getLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      coordinates = Coordinates(21.3891, 39.8579);

      setupPrayerTimes();

      setState(() {});

      return;
    }

    permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.deniedForever) {
      coordinates = Coordinates(21.3891, 39.8579);

      setupPrayerTimes();

      setState(() {});

      return;
    }

    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    coordinates = Coordinates(position.latitude, position.longitude);

    List<Placemark> placemarks = await placemarkFromCoordinates(
      position.latitude,
      position.longitude,
    );

    if (placemarks.isNotEmpty) {
      cityName = placemarks.first.locality ?? 'مدينتك';
    }

    setupPrayerTimes();

    setState(() {});
  }

  @override
  void initState() {
    super.initState();

    getLocation();

    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      updateRemainingTime();
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void setupPrayerTimes() {
    final params = CalculationMethod.muslim_world_league.getParameters();

    prayerTimes = PrayerTimes.today(coordinates!, params);

    updateRemainingTime();
  }

  void updateRemainingTime() {
    if (prayerTimes == null) return;

    final now = DateTime.now();

    Prayer nextPrayer = prayerTimes!.nextPrayer();

    if (nextPrayer == Prayer.none) {
      return;
    }

    DateTime? nextPrayerDate = prayerTimes!.timeForPrayer(nextPrayer);

    if (nextPrayerDate == null) {
      return;
    }

    Duration diff = nextPrayerDate.difference(now);
    Prayer currentPrayer = prayerTimes!.currentPrayer();

    if (currentPrayer != Prayer.none) {
      DateTime? currentPrayerTime = prayerTimes!.timeForPrayer(currentPrayer);

      if (currentPrayerTime != null) {
        Duration totalDuration = nextPrayerDate.difference(currentPrayerTime);

        Duration passedDuration = now.difference(currentPrayerTime);

        if (totalDuration.inSeconds > 0) {
          prayerProgress = passedDuration.inSeconds / totalDuration.inSeconds;

          prayerProgress = prayerProgress.clamp(0.0, 1.0);
        }
      }
    }
    final hour = nextPrayerDate.hour == 0
        ? 12
        : nextPrayerDate.hour > 12
        ? nextPrayerDate.hour - 12
        : nextPrayerDate.hour;

    final period = nextPrayerDate.hour >= 12 ? 'مساءً' : 'صباحًا';

    setState(() {
      nextPrayerName = getPrayerName(nextPrayer);

      nextPrayerTime =
          '${hour.toString().padLeft(2, '0')}:'
          '${nextPrayerDate.minute.toString().padLeft(2, '0')} '
          '$period';

      remainingTime =
          '${diff.inHours.toString().padLeft(2, '0')}:'
          '${(diff.inMinutes % 60).toString().padLeft(2, '0')}:'
          '${(diff.inSeconds % 60).toString().padLeft(2, '0')}';
    });
  }

  String getPrayerName(Prayer prayer) {
    switch (prayer) {
      case Prayer.fajr:
        return 'الفجر';

      case Prayer.sunrise:
        return 'الشروق';

      case Prayer.dhuhr:
        return 'الظهر';

      case Prayer.asr:
        return 'العصر';

      case Prayer.maghrib:
        return 'المغرب';

      case Prayer.isha:
        return 'العشاء';

      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (prayerTimes == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F5),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFD9F2EC), Color(0xFFF3F7F6)],
          ),

          image: DecorationImage(
            image: AssetImage('assets/images/pattern.png'),
            fit: BoxFit.cover,
            opacity: 0.07,
          ),
        ),

        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 18),
                // العنوان
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22),

                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),

                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.55),
                              shape: BoxShape.circle,
                            ),

                            child: const Icon(
                              Icons.mosque_rounded,
                              color: Color(0xFF146554),
                              size: 26,
                            ),
                          ),

                          const SizedBox(width: 14),

                          ShaderMask(
                            shaderCallback: (bounds) {
                              return const LinearGradient(
                                colors: [Color(0xFF123B34), Color(0xFF1D6F5E)],
                              ).createShader(bounds);
                            },

                            child: const Text(
                              'أدعية وأذكار المسلم',
                              style: TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),

                          const SizedBox(width: 14),

                          Container(
                            padding: const EdgeInsets.all(10),

                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.55),
                              shape: BoxShape.circle,
                            ),

                            child: const Icon(
                              Icons.mosque_rounded,
                              color: Color(0xFF146554),
                              size: 22,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      Align(
                        alignment: Alignment.center,

                        child: Container(
                          width: 90,
                          height: 4,

                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(50),

                            gradient: const LinearGradient(
                              colors: [Color(0xFF1B7C68), Color(0x5528C7A5)],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                // البطاقات العلوية
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),

                  child: Container(
                    padding: const EdgeInsets.all(10),

                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(38),
                    ),

                    child: GridView.count(
                      crossAxisCount: 3,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.88,

                      children: [
                        TopCard(
                          title: 'أذكار النوم',
                          icon: Icons.bed,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AthkarPage(
                                  title: 'أذكار النوم',
                                  athkar: sleepAthkar,
                                ),
                              ),
                            );
                          },
                        ),

                        TopCard(
                          title: 'أذكار المساء',
                          icon: Icons.nightlight_round,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AthkarPage(
                                  title: 'أذكار المساء',
                                  athkar: eveningAthkar,
                                ),
                              ),
                            );
                          },
                        ),

                        TopCard(
                          title: 'أذكار الصباح',
                          icon: Icons.wb_sunny,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AthkarPage(
                                  title: 'أذكار الصباح',
                                  athkar: morningAthkar,
                                ),
                              ),
                            );
                          },
                        ),

                        TopCard(
                          title: 'أوقات الصلاة',
                          icon: Icons.access_time,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const PrayerTimesPage(),
                              ),
                            );
                          },
                        ),

                        TopCard(
                          title: 'أذكار بعد الصلاة',
                          icon: Icons.mosque,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AfterPrayerAthkarPage(),
                              ),
                            );
                          },
                        ),

                        TopCard(
                          title: 'أذكار الاستيقاظ',
                          icon: Icons.alarm,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AthkarPage(
                                  title: 'أذكار الاستيقاظ',
                                  athkar: wakeAthkar,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                // الأيقونات الوسطى
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),

                  child: Container(
                    padding: const EdgeInsets.all(20),

                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(38),
                    ),

                    child: GridView.count(
                      crossAxisCount: 3,
                      mainAxisExtent: 125,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 20,
                      childAspectRatio: 0.9,

                      children: [
                        FeatureItem(
                          title: 'التلاوة',
                          icon: Icons.volume_up,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const RecitationPage(),
                              ),
                            );
                          },
                        ),

                        FeatureItem(
                          title: 'القرآن',
                          icon: Icons.menu_book,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const QuranPage(),
                              ),
                            );
                          },
                        ),

                        FeatureItem(
                          title: 'أدعية الأنبياء',
                          icon: Icons.favorite,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const ProphetsDuaPage(),
                              ),
                            );
                          },
                        ),

                        FeatureItem(title: 'القبلة', icon: Icons.explore),

                        FeatureItem(
                          title: 'التسبيح',
                          icon: Icons.blur_circular,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const TasbeehPage(),
                              ),
                            );
                          },
                        ),

                        FeatureItem(title: 'قيمنا', icon: Icons.star),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                // الصلاة القادمة
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),

                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 18,
                    ),

                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(34),

                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,

                        colors: [Color(0xFF0B3B36), Color(0xFF0F766A)],
                      ),

                      border: Border.all(
                        color: const Color(0xFFE7C98A),
                        width: 1.5,
                      ),
                    ),

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(14),

                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.10),
                                borderRadius: BorderRadius.circular(18),
                              ),

                              child: const Icon(
                                Icons.access_time_filled_rounded,
                                color: Color(0xFFE7C98A),
                                size: 24,
                              ),
                            ),

                            const Spacer(),

                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),

                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(30),
                              ),

                              child: Text(
                                cityName,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 22),

                        Text(
                          nextPrayerName,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 34,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.5,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          nextPrayerTime,
                          style: TextStyle(
                            color: Color(0xFFE7C98A),
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        const SizedBox(height: 28),

                        ClipRRect(
                          borderRadius: BorderRadius.circular(20),

                          child: LinearProgressIndicator(
                            value: prayerProgress,
                            minHeight: 8,
                            backgroundColor: Colors.white24,
                            valueColor: AlwaysStoppedAnimation(
                              Color(0xFFE7C98A),
                            ),
                          ),
                        ),

                        const SizedBox(height: 18),

                        const Text(
                          'متبقي على الأذان',
                          style: TextStyle(
                            color: Colors.white60,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),

                        const SizedBox(height: 6),

                        Text(
                          remainingTime,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class TopCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback? onTap;

  const TopCard({
    super.key,
    required this.title,
    required this.icon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(34),

          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.10),
              blurRadius: 25,
              offset: Offset(0, 8),
            ),
          ],

          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0B4D47), Color(0xFF19B99A)],
          ),
        ),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 48),

            const SizedBox(height: 16),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),

              child: Text(
                title,
                textAlign: TextAlign.center,

                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FeatureItem extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback? onTap;

  const FeatureItem({
    super.key,
    required this.title,
    required this.icon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: AnimatedScale(
        duration: const Duration(milliseconds: 120),
        scale: 1,

        child: GestureDetector(
          onTap: onTap,

          child: Container(
            height: 118,
            margin: const EdgeInsets.symmetric(horizontal: 6),

            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),

              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFFFFFFF), Color(0xFFF3F7F6)],
              ),

              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 18,
                  offset: const Offset(0, 10),
                ),
              ],

              border: Border.all(color: Colors.white.withOpacity(0.7)),
            ),

            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(18),

                  decoration: BoxDecoration(
                    shape: BoxShape.circle,

                    gradient: const LinearGradient(
                      colors: [Color(0xFF15725F), Color(0xFF25A58A)],
                    ),

                    boxShadow: [
                      BoxShadow(
                        color: Colors.green.withOpacity(0.18),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),

                  child: Icon(icon, color: Colors.white, size: 26),
                ),

                const SizedBox(height: 12),

                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF18342E),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
