import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/providers/shell_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../sync/presentation/pages/account_page.dart';
import '../widgets/tv_focusable.dart';
import 'tv_downloads_page.dart';
import 'tv_home_page.dart';
import 'tv_mylist_page.dart';
import 'tv_search_page.dart';

class TvShell extends ConsumerWidget {
  const TvShell({super.key});

  static const List<String> _labels = <String>[
    'Home',
    'Search',
    'Downloads',
    'My List',
    'Profile',
  ];

  static const List<IconData> _icons = <IconData>[
    Icons.home,
    Icons.search,
    Icons.download,
    Icons.bookmark,
    Icons.person,
  ];

  static const List<Widget> _pages = <Widget>[
    TvHomePage(),
    TvSearchPage(),
    TvDownloadsPage(),
    TvMyListPage(),
    AccountPage(),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int index = ref.watch(shellNavProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Container(
            width: 210,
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
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const Padding(
                      padding: EdgeInsets.only(left: AppSpacing.md),
                      child: Text('NETFLUX', style: AppTextStyles.wordmark),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    ...List<Widget>.generate(_labels.length, (int i) {
                      final bool selected = i == index;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                        child: TvFocusable(
                          key: ValueKey<String>('tv-nav-$i'),
                          autofocus: i == 0,
                          borderRadius: AppSpacing.radiusMd,
                          onSelect: () =>
                              ref.read(shellNavProvider.notifier).goTo(i),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.md,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? Colors.white.withValues(alpha: 0.10)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusMd,
                              ),
                            ),
                            child: Row(
                              children: <Widget>[
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 160),
                                  width: 3,
                                  height: 20,
                                  margin: const EdgeInsets.only(
                                    right: AppSpacing.md,
                                  ),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? AppColors.accent
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                                Icon(
                                  _icons[i],
                                  color: selected
                                      ? AppColors.primaryText
                                      : AppColors.mutedText,
                                  size: 22,
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: Text(
                                    _labels[i],
                                    style: AppTextStyles.tvBody.copyWith(
                                      fontSize: 16,
                                      color: selected
                                          ? AppColors.primaryText
                                          : AppColors.mutedText,
                                      fontWeight: selected
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ),
          Expanded(child: _pages[index]),
        ],
      ),
    );
  }
}
