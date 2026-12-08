import 'package:flutter/painting.dart';

class AppColors {
  static const emerald = Color(0xFF0B7A5A);
  static const emeraldLight = Color(0xFF14A37A);
  static const forest = Color(0xFF062A20);
  static const forestDeep = Color(0xFF031811);
  static const gold = Color(0xFFD4AF37);
  static const goldLight = Color(0xFFF3DA7A);
  static const goldDark = Color(0xFF8C6D12);
  static const woodBrown = Color(0xFF7A4A2A);

  /// [light, base, dark] colours for the three bead styles.
  static List<Color> bead(int style) {
    switch (style) {
      case 1:
        return const [Color(0xFFFFD58A), Color(0xFFD9851E), Color(0xFF6B3A06)];
      case 2:
        return const [Color(0xFF6FE3B6), Color(0xFF0B9066), Color(0xFF03402E)];
      default:
        return const [Color(0xFFC99467), Color(0xFF7A4A2A), Color(0xFF331B0C)];
    }
  }
}
