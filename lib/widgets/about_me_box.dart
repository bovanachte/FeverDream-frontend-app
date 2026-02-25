
import 'package:flutter/material.dart';

class AboutMeBox extends StatelessWidget {
  final String? aboutMe;

  const AboutMeBox({this.aboutMe});

  @override
  Widget build(BuildContext context) {
    final text = (aboutMe != null && aboutMe!.isNotEmpty)
        ? aboutMe!
        : "Tell us about yourself and your care preferences...";
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.black,
          fontSize: 13,
        ),
      ),
    );
  }
}