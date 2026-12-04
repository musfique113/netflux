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
                    NavigationRail(
                      selectedIndex: index,
                      onDestinationSelected: (int value) =>
                          ref.read(shellNavProvider.notifier).goTo(value),
                      backgroundColor: AppColors.surface,
                      selectedIconTheme: const IconThemeData(
                        color: AppColors.primaryText,
                      ),
                      unselectedIconTheme: const IconThemeData(
                        color: AppColors.mutedText,
                      ),
                      selectedLabelTextStyle: const TextStyle(
                        color: AppColors.primaryText,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                      unselectedLabelTextStyle: const TextStyle(
                        color: AppColors.mutedText,
                        fontSize: 11,
                      ),
                      labelType: NavigationRailLabelType.all,
                      leading: Padding(
                        padding: const EdgeInsets.only(top: 16, bottom: 8),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.accent,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          alignment: Alignment.center,
                          child: const Text(
                            'N',
                            style: TextStyle(
                              color: AppColors.primaryText,
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                      destinations: const <NavigationRailDestination>[
                        NavigationRailDestination(
                          icon: Icon(Icons.home),
                          label: Text('Home'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.search),
                          label: Text('Search'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.download),
                          label: Text('Downloads'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.bookmark),
                          label: Text('My List'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.person),
                          label: Text('Profile'),
                        ),
                      ],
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
