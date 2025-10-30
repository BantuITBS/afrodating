import 'package:flutter/material.dart';

class SectionHeader extends StatelessWidget {
  final String title;
  final double underlineWidth;
  final double underlineHeight;
  final VoidCallback? onNotificationsPressed;

  const SectionHeader({
    super.key,
    required this.title,
    this.underlineWidth = 70,
    this.underlineHeight = 4,
    this.onNotificationsPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontFamily: 'PlayfairDisplay',
                  fontSize: 32,
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            IconButton(
              onPressed: onNotificationsPressed,
              icon: const Icon(
                Icons.notifications,
                color: Colors.white,
                size: 28,
              ),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(
                minWidth: 40,
                minHeight: 40,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          width: underlineWidth,
          height: underlineHeight,
          decoration: BoxDecoration(
            color: const Color(0xFFE52D71),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ],
    );
  }
}