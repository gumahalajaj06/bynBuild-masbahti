import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/athkar.dart';
import '../../core/constants/strings.dart';
import '../../core/platform/platform_utils.dart';
import '../../core/theme/app_colors.dart';
import '../controllers/providers.dart';
import '../services/feedback_service.dart';
import '../widgets/adaptive_sheet.dart';
import '../widgets/bead_ring.dart';
import '../widgets/mosque_background.dart';
import '../widgets/tasbeeh_button.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 180), value: 1.0);

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  void _onTap() {
    final goalReached = ref.read(tasbeehProvider.notifier).tap();
    final s = ref.read(settingsProvider);
    if (goalReached) {
      FeedbackService.goal(haptics: s.haptics);
    } else {
      FeedbackService.tap(haptics: s.haptics, sound: s.sound);
    }
    _anim.forward(from: 0);
  }

  Future<void> _chooseDhikr(String lang) async {
    final id = await showAdaptiveChoices<int>(context,
        title: tr(lang, 'chooseDhikr'),
        cancelLabel: tr(lang, 'cancel'),
        choices: [
          for (final d in kAthkar)
            SheetChoice(d.id, lang == 'ar' ? d.ar : d.en)
        ]);
    if (id != null) ref.read(tasbeehProvider.notifier).changeDhikr(id);
  }

  Future<void> _more(String lang) async {
    final choice = await showAdaptiveChoices<String>(context,
        title: tr(lang, 'more'),
        cancelLabel: tr(lang, 'cancel'),
        choices: [
          SheetChoice('dhikr', tr(lang, 'chooseDhikr')),
          SheetChoice('goal', tr(lang, 'setGoal')),
        ]);
    if (!mounted) return;
    if (choice == 'dhikr') {
      await _chooseDhikr(lang);
    } else if (choice == 'goal') {
      final g = await showAdaptiveChoices<int>(context,
          title: tr(lang, 'setGoal'),
          cancelLabel: tr(lang, 'cancel'),
          choices: [for (final g in kGoalPresets) SheetChoice(g, '$g')]);
      if (g != null) ref.read(tasbeehProvider.notifier).setGoal(g);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(settingsProvider.select((s) => s.locale));
    final dhikrId = ref.watch(tasbeehProvider.select((s) => s.dhikrId));
    final rounds = ref.watch(tasbeehProvider.select((s) => s.rounds));
    final d = kAthkar[dhikrId.clamp(0, kAthkar.length - 1)];
    final ios = PlatformUtils.isIOS;

    return Stack(
      fit: StackFit.expand,
      children: [
        const RepaintBoundary(
            child: CustomPaint(painter: MosqueBackgroundPainter())),
        SafeArea(
          child: Column(
            children: [
              Expanded(
                flex: 6,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _onTap,
                  child: BeadRing(animation: _anim),
                ),
              ),
              GestureDetector(
                onTap: () => _chooseDhikr(lang),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.forest.withAlpha(200),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.gold, width: 1.2),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(d.ar,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 22,
                              color: AppColors.goldLight,
                              fontWeight: FontWeight.w700,
                              decoration: TextDecoration.none)),
                      if (lang == 'en')
                        Text(d.en,
                            style: TextStyle(
                                fontSize: 13,
                                color: AppColors.goldLight.withAlpha(190),
                                decoration: TextDecoration.none)),
                      Text('${tr(lang, 'round')}: $rounds',
                          style: TextStyle(
                              fontSize: 12,
                              color: AppColors.goldLight.withAlpha(170),
                              decoration: TextDecoration.none)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  RoundIconButton(
                    icon: ios ? CupertinoIcons.arrow_counterclockwise : Icons.refresh_rounded,
                    semanticLabel: tr(lang, 'reset'),
                    onTap: () {
                      FeedbackService.select(
                          haptics: ref.read(settingsProvider).haptics);
                      ref.read(tasbeehProvider.notifier).reset();
                    },
                  ),
                  TasbeehButton(onTap: _onTap, label: tr(lang, 'tasbeeh')),
                  RoundIconButton(
                    icon: ios ? CupertinoIcons.ellipsis : Icons.more_horiz_rounded,
                    semanticLabel: tr(lang, 'more'),
                    onTap: () => _more(lang),
                  ),
                ],
              ),
              const SizedBox(height: 14),
            ],
          ),
        ),
      ],
    );
  }
}
