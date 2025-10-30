import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class ModalShell extends StatelessWidget {
  final String title;
  final Widget body;
  final List<Color> gradient;
  final VoidCallback onClose; // Add this callback

  const ModalShell({
    super.key,
    required this.title,
    required this.body,
    required this.onClose, // Make it required
    this.gradient = const [Color(0xFFE52D71), Color(0xFF2C003E)],
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Header
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: gradient),
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 20,
                      color: Colors.white,
                      fontWeight: FontWeight.w600)),
              IconButton(
                icon: const Icon(FontAwesomeIcons.times,
                    color: Colors.white, size: 20),
                onPressed: onClose, // Use the callback directly
              ),
            ],
          ),
        ),
        // Body
        Padding(padding: const EdgeInsets.all(25), child: body),
      ],
    );
  }
}