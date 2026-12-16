import 'package:flutter/services.dart';

enum AppHapticType { none, light, medium, selection, success }

class AppHaptic {
  const AppHaptic._();

  static void fire(AppHapticType type) {
    switch (type) {
      case AppHapticType.none:
        break;
      case AppHapticType.light:
        HapticFeedback.lightImpact();
      case AppHapticType.medium:
        HapticFeedback.mediumImpact();
      case AppHapticType.selection:
        HapticFeedback.selectionClick();
      case AppHapticType.success:
        HapticFeedback.mediumImpact();
    }
  }
}
