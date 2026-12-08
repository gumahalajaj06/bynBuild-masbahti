import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show Theme;

class PlatformUtils {
  static bool get isIOS => defaultTargetPlatform == TargetPlatform.iOS;

  static Brightness brightnessOf(BuildContext c) =>
      isIOS ? CupertinoTheme.brightnessOf(c) : Theme.of(c).brightness;
}
