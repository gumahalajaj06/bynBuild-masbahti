import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/fonts.dart';
import '../../core/constants/strings.dart';
import '../../core/platform/platform_utils.dart';
import '../../core/theme/app_colors.dart';
import '../controllers/providers.dart';
import '../widgets/adaptive_sheet.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final c = ref.read(settingsProvider.notifier);
    final lang = s.locale;
    final ios = PlatformUtils.isIOS;
    final dark = PlatformUtils.brightnessOf(context) == Brightness.dark;
    final fg = dark ? Colors.white : AppColors.forest;

    Widget label(String k) => Text(tr(lang, k),
        style: TextStyle(color: fg, fontSize: 16, decoration: TextDecoration.none));

    Widget toggle(String k, bool v, ValueChanged<bool> on) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Row(children: [
            Expanded(child: label(k)),
            ios
                ? CupertinoSwitch(value: v, activeColor: AppColors.emerald, onChanged: on)
                : Switch(value: v, onChanged: on),
          ]),
        );

    Widget segmented<T extends Object>(String k, T value, Map<T, String> opts, ValueChanged<T> on) =>
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            label(k),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ios
                  ? CupertinoSlidingSegmentedControl<T>(
                      groupValue: value,
                      children: {for (final e in opts.entries) e.key: Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Text(e.value, style: const TextStyle(fontSize: 13)))},
                      onValueChanged: (v) {
                        if (v != null) on(v);
                      },
                    )
                  : SegmentedButton<T>(
                      segments: [for (final e in opts.entries) ButtonSegment<T>(value: e.key, label: Text(e.value))],
                      selected: {value},
                      onSelectionChanged: (v) => on(v.first),
                    ),
            ),
          ]),
        );

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 12),
      children: [
        segmented<String>('theme', s.themeMode,
            {'system': tr(lang, 'system'), 'light': tr(lang, 'light'), 'dark': tr(lang, 'dark')}, c.setThemeMode),
        segmented<String>('language', s.locale, {'ar': 'العربية', 'en': 'English'}, c.setLocale),
        segmented<int>('bead', s.bead,
            {0: tr(lang, 'wood'), 1: tr(lang, 'amber'), 2: tr(lang, 'emerald')}, c.setBead),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: GestureDetector(
            key: const Key('font_row'),
            behavior: HitTestBehavior.opaque,
            onTap: () async {
              final v = await showAdaptiveChoices<String>(context,
                  title: tr(lang, 'font'),
                  cancelLabel: tr(lang, 'cancel'),
                  choices: [
                    SheetChoice(kSystemFont, tr(lang, 'systemFont')),
                    for (final f in kArabicFonts) SheetChoice(f.family, f.label),
                  ]);
              if (v != null) c.setFont(v);
            },
            child: Row(children: [
              Expanded(child: label('font')),
              Text(
                  s.font == kSystemFont ? tr(lang, 'systemFont') : s.font,
                  style: TextStyle(
                      color: fg.withAlpha(160),
                      fontSize: 15,
                      decoration: TextDecoration.none)),
            ]),
          ),
        ),
        toggle('haptics', s.haptics, c.setHaptics),
        toggle('sound', s.sound, c.setSound),
        toggle('autoNext', s.autoNext, c.setAutoNext),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: GestureDetector(
            onTap: () async {
              final ok = await showAdaptiveConfirm(context,
                  message: tr(lang, 'clearConfirm'),
                  okLabel: tr(lang, 'ok'),
                  cancelLabel: tr(lang, 'cancel'));
              if (ok) {
                await ref.read(repositoryProvider).clearHistory();
                ref.invalidate(statsProvider);
              }
            },
            child: Text(tr(lang, 'clear'),
                style: const TextStyle(color: Color(0xFFD64545), fontSize: 16, decoration: TextDecoration.none)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
          child: Text(tr(lang, 'privacy'),
              style: TextStyle(color: fg.withAlpha(150), fontSize: 12, decoration: TextDecoration.none)),
        ),
      ],
    );
  }
}
