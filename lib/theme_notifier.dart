import 'package:flutter/material.dart';

class ThemeNotifier {
  // A global notifier tracking whether dark mode is active
  static final ValueNotifier<bool> isDarkMode = ValueNotifier<bool>(false);

  static void toggleTheme(bool value) {
    isDarkMode.value = value;
  }
}
