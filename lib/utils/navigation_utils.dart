import 'package:feverdream_frontend/home.dart';
import 'package:flutter/material.dart';

/// Navigates back to the root [HomeScreen] and switches to [index].
/// Pops the entire navigation stack back to the first route (HomeScreen),
/// then tells HomeScreen to activate the given tab.
void openRootHome(BuildContext context, {int index = 0}) {
  HomeScreen.navigateToTab(index);
  Navigator.of(context).popUntil((route) => route.isFirst);
}
