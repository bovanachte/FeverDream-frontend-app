
import 'package:feverdream_frontend/theme/app_colors.dart';
import 'package:flutter/material.dart';

class AboutMeBox extends StatelessWidget {
  final String? aboutMe;

  const AboutMeBox({this.aboutMe});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final hasContent = aboutMe != null && aboutMe!.isNotEmpty;

    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 88),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: c.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.textTertiary.withValues(alpha: 0.3), width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              hasContent ? aboutMe! : "Tap to add a note about yourself...",
              style: TextStyle(
                color: hasContent ? c.textPrimary : c.textTertiary,
                fontSize: 14,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Icon(Icons.edit_outlined, size: 16, color: c.textTertiary),
        ],
      ),
    );
  }
}