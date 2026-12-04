import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/device/tv_detection.dart';
import 'core/providers/shell_providers.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'features/downloads/presentation/pages/downloads_page.dart';
import 'features/home/presentation/pages/home_page.dart';
import 'features/mylist/presentation/pages/mylist_page.dart';
import 'features/search/presentation/pages/search_page.dart';
import 'features/sync/presentation/providers/sync_providers.dart';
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

class AppShell extends ConsumerWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(syncControllerProvider);
    final AsyncValue<bool> tvMode = ref.watch(tvModeProvider);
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
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int index = ref.watch(shellNavProvider);
    return Scaffold(
      body: IndexedStack(index: index, children: _pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: index,
        onTap: (int value) => ref.read(shellNavProvider.notifier).goTo(value),
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
          BottomNavigationBarItem(
            icon: Icon(Icons.download),
            label: 'Downloads',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bookmark),
            label: 'My List',
          ),
        ],
      ),
    );
  }
}
