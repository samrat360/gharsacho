import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nepali_utils/nepali_utils.dart';

class CurrentDateDisplay extends StatelessWidget {
  const CurrentDateDisplay({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final adDate = DateFormat('EEEE, MMMM d, yyyy').format(now);
    
    final nepaliNow = NepaliDateTime.now();
    final bsDate = NepaliDateFormat('MMMM d, yyyy BS').format(nepaliNow);

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          adDate,
          style: const TextStyle(
            color: Color(0xFF111827),
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
        Text(
          bsDate,
          style: const TextStyle(
            color: Color(0xFF6B7280),
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
