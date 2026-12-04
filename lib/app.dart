import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/device/tv_detection.dart';
import 'core/layout/app_breakpoints.dart';
import 'core/providers/shell_providers.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'features/downloads/presentation/pages/downloads_page.dart';
import 'features/home/presentation/pages/home_page.dart';
import 'features/mylist/presentation/pages/mylist_page.dart';
import 'features/playback/presentation/widgets/keyboard_shortcuts.dart';
import 'features/search/presentation/pages/search_page.dart';
import 'features/splash/presentation/pages/netflux_splash_screen.dart';
import 'features/sync/presentation/providers/sync_providers.dart';
import 'features/sync/presentation/pages/account_page.dart';
import 'features/tv/presentation/pages/tv_shell.dart';

class NetfluxApp extends StatelessWidget {
  const NetfluxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Netflux',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: const AppShell(),
    );
  }
}

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  bool _splashFinished = false;

  @override
  Widget build(BuildContext context) {
    ref.watch(syncControllerProvider);
    final AsyncValue<bool> tvMode = ref.watch(tvModeProvider);
    if (!_splashFinished) {
      return NetfluxSplashScreen(
        onFinished: () => setState(() => _splashFinished = true),
      );
    }
    return tvMode.when(
      data: (bool isTv) => isTv ? const TvShell() : const PhoneShell(),
      loading: () => const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Text(
            'NETFLUX',
            style: TextStyle(
              color: AppColors.accent,
              fontSize: 32,
              fontWeight: FontWeight.w900,
              letterSpacing: 4,
            ),
          ),
        ),
      ),
      error: (_, _) => const PhoneShell(),
    );
  }
}

class PhoneShell extends ConsumerWidget {
  const PhoneShell({super.key});

  static const List<Widget> _pages = <Widget>[
    HomePage(),
    SearchPage(),
    DownloadsPage(),
    MyListPage(),
    AccountPage(),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int index = ref.watch(shellNavProvider);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final AppBreakpoint breakpoint = breakpointForWidth(
          constraints.maxWidth,
        );
        final double maxWidth = maxContentWidthFor(breakpoint);
        final Widget stack = IndexedStack(
          index: index,
          children: List<Widget>.generate(
            _pages.length,
            (int i) => TickerMode(enabled: i == index, child: _pages[i]),
          ),
        );
        final Widget body = maxWidth.isFinite
            ? Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: stack,
                ),
              )
            : stack;
        final Widget scaffold = useNavRailFor(breakpoint)
            ? Scaffold(
                body: Row(
                  children: <Widget>[
                    _MinimalSideRail(
                      selectedIndex: index,
                      onSelected: (int value) =>
                          ref.read(shellNavProvider.notifier).goTo(value),
                    ),
                    Expanded(child: body),
                  ],
                ),
              )
            : Scaffold(
                body: body,
                bottomNavigationBar: BottomNavigationBar(
                  currentIndex: index,
                  onTap: (int value) =>
                      ref.read(shellNavProvider.notifier).goTo(value),
                  items: const <BottomNavigationBarItem>[
                    BottomNavigationBarItem(
                      icon: Icon(Icons.home),
                      label: 'Home',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.search),
                      label: 'Search',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.download),
                      label: 'Downloads',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.bookmark),
                      label: 'My List',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.person),
                      label: 'Profile',
                    ),
                  ],
                ),
              );
        return ShellShortcuts(
          onAction: (ShellShortcutAction action) {
            if (action == ShellShortcutAction.focusSearch) {
              ref.read(shellNavProvider.notifier).goTo(1);
              ref.read(searchFieldFocusProvider).requestFocus();
            }
          },
          child: scaffold,
        );
      },
    );
  }
}

class _MinimalSideRail extends StatelessWidget {
  const _MinimalSideRail({
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final void Function(int index) onSelected;

  static const List<({IconData icon, String label})> _items =
      <({IconData icon, String label})>[
        (icon: Icons.home, label: 'Home'),
        (icon: Icons.search, label: 'Search'),
        (icon: Icons.download, label: 'Downloads'),
        (icon: Icons.bookmark, label: 'My List'),
        (icon: Icons.person, label: 'Profile'),
      ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 68,
      decoration: BoxDecoration(
        color: const Color(0xFF0A0A0D),
        border: Border(
          right: BorderSide(
            color: Colors.white.withValues(alpha: 0.06),
            width: 1,
          ),
        ),
      ),
      child: SafeArea(
        right: false,
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints box) {
            final bool showLabels = box.maxHeight >= 500;
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (box.maxHeight - 24).clamp(0.0, double.infinity),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const SizedBox(height: 4),
                        const Text(
                          'N',
                          style: TextStyle(
                            color: AppColors.accent,
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.5,
                          ),
                        ),
                        SizedBox(height: showLabels ? 24 : 12),
                        for (int i = 0; i < _items.length; i++)
                          _MinimalRailItem(
                            icon: _items[i].icon,
                            label: _items[i].label,
                            selected: selectedIndex == i,
                            showLabel: showLabels,
                            onTap: () => onSelected(i),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _MinimalRailItem extends StatelessWidget {
  const _MinimalRailItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.showLabel,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final bool showLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: showLabel ? 4 : 3,
          horizontal: 8,
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: showLabel ? 8 : 9),
            decoration: BoxDecoration(
              color: selected
                  ? Colors.white.withValues(alpha: 0.09)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                if (selected)
                  Positioned(
                    left: 0,
                    child: Container(
                      width: 3,
                      height: 18,
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      icon,
                      size: 21,
                      color: selected
                          ? AppColors.primaryText
                          : AppColors.mutedText,
                    ),
                    if (showLabel) ...<Widget>[
                      const SizedBox(height: 3),
                      Text(
                        label,
                        style: TextStyle(
                          color: selected
                              ? AppColors.primaryText
                              : AppColors.mutedText,
                          fontSize: 10,
                          fontWeight: selected
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
