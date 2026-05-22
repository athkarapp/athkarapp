import 'package:audioplayers/audioplayers.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:adhan/adhan.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import '../services/notification_service.dart';

class PrayerTimesPage extends StatefulWidget {
  const PrayerTimesPage({super.key});

  @override
  State<PrayerTimesPage> createState() => _PrayerTimesPageState();
}

class _PrayerTimesPageState extends State<PrayerTimesPage> {
  PrayerTimes? prayerTimes;
  bool isLoading = true;
  Timer? timer;
  final AudioPlayer player = AudioPlayer();

  String lastPlayedPrayer = '';

  String nextPrayerName = '';
  Duration remainingTime = Duration.zero;
  @override
  void initState() {
    super.initState();

    loadPrayerTimes();

    timer = Timer.periodic(const Duration(seconds: 30), (timer) {
      loadPrayerTimes();
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<void> loadPrayerTimes() async {
    try {
      bool serviceEnabled;
      LocationPermission permission;

      serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        await Geolocator.openLocationSettings();

        serviceEnabled = await Geolocator.isLocationServiceEnabled();

        if (!serviceEnabled) {
          await Geolocator.openLocationSettings();

          serviceEnabled = await Geolocator.isLocationServiceEnabled();

          if (!serviceEnabled) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('يجب تشغيل الموقع لاستخدام مواقيت الصلاة'),
                ),
              );
            }

            return;
          }
        }
      }

      permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        setState(() {
          isLoading = false;
        });

        return;
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          isLoading = false;
        });

        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final coordinates = Coordinates(position.latitude, position.longitude);

      final params = CalculationMethod.umm_al_qura.getParameters();

      params.madhab = Madhab.shafi;

      final date = DateComponents.from(DateTime.now());

      final prayers = PrayerTimes(coordinates, date, params);

      final now = DateTime.now();

      final prayerMap = {
        'الفجر': prayers.fajr,
        'الشروق': prayers.sunrise,
        'الظهر': prayers.dhuhr,
        'العصر': prayers.asr,
        'المغرب': prayers.maghrib,
        'العشاء': prayers.isha,
      };

      for (var entry in prayerMap.entries) {
        final difference = entry.value.difference(now).inSeconds;

        if (difference <= 60 &&
            difference >= 0 &&
            lastPlayedPrayer != entry.key) {
          lastPlayedPrayer = entry.key;

          await player.play(AssetSource('sounds/short_adhan.mp3'));

          await NotificationService.showNotification(
            title: 'حان الآن موعد صلاة ${entry.key}',
            body: 'الله أكبر الله أكبر',
          );
        }
      }
      String upcomingPrayer = '';
      Duration timeLeft = Duration.zero;

      for (var entry in prayerMap.entries) {
        if (now.isBefore(entry.value)) {
          upcomingPrayer = entry.key;
          timeLeft = entry.value.difference(now) + const Duration(minutes: 1);
          break;
        }
      }
      if (upcomingPrayer.isEmpty) {
        upcomingPrayer = 'الفجر';

        timeLeft = prayers.fajr.add(const Duration(days: 1)).difference(now);
      }
      setState(() {
        prayerTimes = prayers;
        nextPrayerName = upcomingPrayer;
        remainingTime = timeLeft;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });

      debugPrint(e.toString());
    }
  }

  String formatTime(DateTime time) {
    String formatted = DateFormat('h:mm a').format(time);

    formatted = formatted.replaceAll('AM', 'ص').replaceAll('PM', 'م');

    return formatted;
  }

  Widget prayerTile(String name, DateTime time) {
    final isNextPrayer = name == nextPrayerName;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: isNextPrayer ? Colors.indigo : Colors.teal,
        borderRadius: BorderRadius.circular(24),
      ),

      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,

        children: [
          Text(
            name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          Text(
            formatTime(time),
            style: const TextStyle(color: Colors.white, fontSize: 20),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('مواقيت الصلاة'), centerTitle: true),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),

              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 20),
                    padding: const EdgeInsets.all(16),

                    decoration: BoxDecoration(
                      color: Colors.indigo,
                      borderRadius: BorderRadius.circular(20),
                    ),

                    child: Column(
                      children: [
                        Text(
                          'الصلاة القادمة: $nextPrayerName',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 10),

                        Text(
                          remainingTime.inHours > 0
                              ? 'باقي ${remainingTime.inHours} ساعة و ${remainingTime.inMinutes.remainder(60)} دقيقة'
                              : 'باقي ${remainingTime.inMinutes} دقيقة',

                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    children: [
                      if (prayerTimes == null)
                        const Center(child: CircularProgressIndicator())
                      else
                        Column(
                          children: [
                            prayerTile('الفجر', prayerTimes!.fajr),
                            prayerTile('الشروق', prayerTimes!.sunrise),
                            prayerTile('الظهر', prayerTimes!.dhuhr),
                            prayerTile('العصر', prayerTimes!.asr),
                            prayerTile('المغرب', prayerTimes!.maghrib),
                            prayerTile('العشاء', prayerTimes!.isha),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}
