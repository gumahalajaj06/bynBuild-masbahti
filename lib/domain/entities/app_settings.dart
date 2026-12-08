class AppSettings {
  final String themeMode; // system | light | dark
  final bool haptics;
  final bool sound;
  final bool autoNext;
  final String locale; // ar | en
  final int bead; // 0 wood, 1 amber, 2 emerald
  final String font; // 'system' or an Arabic font family

  const AppSettings({
    this.themeMode = 'system',
    this.haptics = true,
    this.sound = false,
    this.autoNext = false,
    this.locale = 'ar',
    this.bead = 0,
    this.font = 'Cairo',
  });

  AppSettings copyWith(
          {String? themeMode,
          bool? haptics,
          bool? sound,
          bool? autoNext,
          String? locale,
          int? bead,
          String? font}) =>
      AppSettings(
        themeMode: themeMode ?? this.themeMode,
        haptics: haptics ?? this.haptics,
        sound: sound ?? this.sound,
        autoNext: autoNext ?? this.autoNext,
        locale: locale ?? this.locale,
        bead: bead ?? this.bead,
        font: font ?? this.font,
      );

  factory AppSettings.fromMap(Map<String, String> m) => AppSettings(
        themeMode: m['themeMode'] ?? 'system',
        haptics: (m['haptics'] ?? '1') == '1',
        sound: (m['sound'] ?? '0') == '1',
        autoNext: (m['autoNext'] ?? '0') == '1',
        locale: m['locale'] ?? 'ar',
        bead: int.tryParse(m['bead'] ?? '0') ?? 0,
        font: m['font'] ?? 'Cairo',
      );
}
