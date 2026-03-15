

import 'package:feverdream_frontend/theme/app_colors.dart';
import 'package:flutter/material.dart';

class AddChildCard extends StatelessWidget {
  const AddChildCard();

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);

    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: c.inputFieldBackground,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.add,
            color: c.textPrimary,
            size: 20,
          ),
          const SizedBox(height: 4),
          Text(
            "Add\nChild",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: c.textPrimary,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
