import 'package:flutter/material.dart';

class ZekrCard extends StatelessWidget {
  final String zekr;
  final int remaining;
  final VoidCallback onTap;

  const ZekrCard({
    super.key,
    required this.zekr,
    required this.remaining,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.all(24),

      decoration: BoxDecoration(
        color: const Color(0xfff8f5ff),
        borderRadius: BorderRadius.circular(30),

        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 25,
            offset: const Offset(0, 6),
          ),
        ],
      ),

      child: Column(
        children: [
          Text(
            zekr,
            textAlign: TextAlign.center,

            style: const TextStyle(
              fontSize: 26,
              height: 1.8,
              fontWeight: FontWeight.bold,
              color: Color(0xff222222),
            ),
          ),

          const SizedBox(height: 24),

          GestureDetector(
            onTap: onTap,

            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),

              decoration: BoxDecoration(
                color: const Color(0xff6C63FF),
                borderRadius: BorderRadius.circular(20),
              ),

              child: Text(
                'المتبقي: $remaining',
                textAlign: TextAlign.center,

                style: const TextStyle(
                  color: const Color(0xfff8f5ff),
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
