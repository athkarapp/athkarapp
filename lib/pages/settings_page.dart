import 'package:flutter/material.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool darkMode = false;
  bool prayerNotifications = true;
  bool beforePrayerAlert = true;
  bool afterPrayerAlert = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),

      appBar: AppBar(
        backgroundColor: const Color(0xFF0F8B8D),
        centerTitle: true,
        title: const Text(
          'الإعدادات',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),

            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('الوضع الليلي'),
                  secondary: const Icon(Icons.dark_mode),
                  value: darkMode,
                  onChanged: (value) {
                    setState(() {
                      darkMode = value;
                    });
                  },
                ),

                const Divider(),

                SwitchListTile(
                  title: const Text('إشعارات أوقات الصلاة'),
                  secondary: const Icon(Icons.notifications_active),
                  value: prayerNotifications,
                  onChanged: (value) {
                    setState(() {
                      prayerNotifications = value;
                    });
                  },
                ),

                const Divider(),

                SwitchListTile(
                  title: const Text('تنبيه قبل الصلاة'),
                  secondary: const Icon(Icons.alarm),
                  value: beforePrayerAlert,
                  onChanged: (value) {
                    setState(() {
                      beforePrayerAlert = value;
                    });
                  },
                ),

                const Divider(),

                SwitchListTile(
                  title: const Text('تنبيه بعد الصلاة'),
                  secondary: const Icon(Icons.mosque),
                  value: afterPrayerAlert,
                  onChanged: (value) {
                    setState(() {
                      afterPrayerAlert = value;
                    });
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
