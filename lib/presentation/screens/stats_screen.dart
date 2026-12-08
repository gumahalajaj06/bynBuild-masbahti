import 'package:flutter/cupertino.dart' show CupertinoActivityIndicator;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/athkar.dart';
import '../../core/constants/strings.dart';
import '../../core/platform/platform_utils.dart';
import '../../core/theme/app_colors.dart';
import '../controllers/providers.dart';

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(settingsProvider.select((s) => s.locale));
    final async = ref.watch(statsProvider);
    final dark = PlatformUtils.brightnessOf(context) == Brightness.dark;
    final fg = dark ? Colors.white : AppColors.forest;
    final card = dark ? const Color(0xFF12352A) : const Color(0xFFE6F3EE);

    return async.when(
      loading: () => Center(child: PlatformUtils.isIOS ? const CupertinoActivityIndicator() : const CircularProgressIndicator(strokeWidth: 2.5)),
      error: (e, _) => Center(child: Text('$e', style: TextStyle(color: fg))),
      data: (s) {
        if (s.total == 0) {
          return Center(
              child: Text(tr(lang, 'noData'),
                  style: TextStyle(color: fg, fontSize: 16, decoration: TextDecoration.none)));
        }
        final maxDay = s.days.fold<int>(1, (m, d) => d.count > m ? d.count : m);
        Widget box(Widget child) => Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(16)),
              child: child,
            );
        TextStyle t(double size, {bool bold = false}) => TextStyle(
            color: fg,
            fontSize: size,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
            decoration: TextDecoration.none);

        return ListView(
          padding: const EdgeInsets.only(top: 16, bottom: 24),
          children: [
            box(Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(children: [Text('${s.today}', style: t(34, bold: true)), Text(tr(lang, 'today'), style: t(13))]),
                Column(children: [Text('${s.total}', style: t(34, bold: true)), Text(tr(lang, 'total'), style: t(13))]),
              ],
            )),
            box(Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tr(lang, 'last7'), style: t(15, bold: true)),
                const SizedBox(height: 12),
                for (final d in s.days.reversed)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(children: [
                      SizedBox(width: 84, child: Text(d.day.substring(5), style: t(12))),
                      Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: FractionallySizedBox(
                            widthFactor: (d.count / maxDay).clamp(0.02, 1.0),
                            child: Container(
                              height: 14,
                              decoration: BoxDecoration(
                                  color: AppColors.emerald,
                                  borderRadius: BorderRadius.circular(7)),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text('${d.count}', style: t(12, bold: true)),
                    ]),
                  ),
              ],
            )),
            box(Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tr(lang, 'byDhikr'), style: t(15, bold: true)),
                const SizedBox(height: 8),
                for (final e in s.byDhikr)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(children: [
                      Expanded(
                          child: Text(
                              lang == 'ar' ? kAthkar[e.dhikrId].ar : kAthkar[e.dhikrId].en,
                              style: t(14))),
                      Text('${e.count}', style: t(14, bold: true)),
                    ]),
                  ),
              ],
            )),
          ],
        );
      },
    );
  }
}
