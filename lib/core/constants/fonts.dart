/// Arabic Google Fonts offered in Settings. `family` must match the folder /
/// family name written by tool/download_fonts.py into pubspec.yaml.
class AppFont {
  final String family;
  final String label;
  const AppFont(this.family, this.label);
}

const String kSystemFont = 'system';

const List<AppFont> kArabicFonts = [
  AppFont('Cairo', 'Cairo'),
  AppFont('Tajawal', 'Tajawal'),
  AppFont('Almarai', 'Almarai'),
  AppFont('Amiri', 'Amiri'),
  AppFont('Noto Kufi Arabic', 'Noto Kufi'),
  AppFont('Noto Naskh Arabic', 'Noto Naskh'),
  AppFont('IBM Plex Sans Arabic', 'IBM Plex Sans Arabic'),
  AppFont('El Messiri', 'El Messiri'),
  AppFont('Changa', 'Changa'),
  AppFont('Readex Pro', 'Readex Pro'),
];

String? fontFamilyOf(String key) {
  if (key == kSystemFont) return null;
  for (final f in kArabicFonts) {
    if (f.family == key) return f.family;
  }
  return null;
}
