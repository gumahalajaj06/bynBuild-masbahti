import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/strings.dart';
import '../../core/platform/platform_utils.dart';
import '../../core/theme/app_colors.dart';
import '../controllers/providers.dart';
import 'home_screen.dart';
import 'settings_screen.dart';
import 'stats_screen.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> with WidgetsBindingObserver {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      ref.read(tasbeehProvider.notifier).flush();
    }
  }

  Widget _page(int i) => const [HomeScreen(), StatsScreen(), SettingsScreen()][i];

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(settingsProvider.select((s) => s.locale));
    final titles = [tr(lang, 'home'), tr(lang, 'stats'), tr(lang, 'settings')];

    if (PlatformUtils.isIOS) {
      return CupertinoTabScaffold(
        tabBar: CupertinoTabBar(
          backgroundColor: AppColors.forest,
          activeColor: AppColors.gold,
          inactiveColor: AppColors.goldLight.withAlpha(150),
          onTap: (i) {
            if (i == 1) ref.invalidate(statsProvider);
          },
          items: [
            BottomNavigationBarItem(icon: const Icon(CupertinoIcons.circle_grid_hex), label: titles[0]),
            BottomNavigationBarItem(icon: const Icon(CupertinoIcons.chart_bar), label: titles[1]),
            BottomNavigationBarItem(icon: const Icon(CupertinoIcons.gear), label: titles[2]),
          ],
        ),
        tabBuilder: (context, i) => CupertinoTabView(
          builder: (context) => CupertinoPageScaffold(
            navigationBar: CupertinoNavigationBar(
              backgroundColor: AppColors.forest,
              middle: Text(i == 0 ? tr(lang, 'appName') : titles[i],
                  style: const TextStyle(color: AppColors.gold)),
            ),
            child: _page(i),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(_index == 0 ? tr(lang, 'appName') : titles[_index])),
      body: _page(_index),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) {
          if (i == 1) ref.invalidate(statsProvider);
          setState(() => _index = i);
        },
        destinations: [
          NavigationDestination(icon: const Icon(Icons.blur_circular_rounded), label: titles[0]),
          NavigationDestination(icon: const Icon(Icons.bar_chart_rounded), label: titles[1]),
          NavigationDestination(icon: const Icon(Icons.settings_rounded), label: titles[2]),
        ],
      ),
    );
  }
}
