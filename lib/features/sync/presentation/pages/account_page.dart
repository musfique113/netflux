import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_format.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../library/presentation/widgets/tmdb_key_card.dart';
import '../../../profiles/presentation/widgets/profile_switcher_card.dart';
import '../../domain/entities/sync_status.dart';
import '../../domain/entities/sync_user.dart';
import '../providers/sync_providers.dart';

class AccountPage extends ConsumerWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<SyncUser?> user = ref.watch(authUserProvider);
    final AsyncValue<SyncStatus> status = ref.watch(syncControllerProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Settings')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: <Widget>[
          const ProfileSwitcherCard(),
          const SizedBox(height: AppSpacing.lg),
          const TmdbKeyCard(),
          const SizedBox(height: AppSpacing.lg),
          status.when(
            data: (SyncStatus value) => _StatusCard(status: value),
            loading: () => const _StatusCard(
              status: SyncStatus(enabled: false, signedIn: false),
            ),
            error: (Object error, _) => _StatusCard(
              status: const SyncStatus(
                enabled: true,
                signedIn: false,
                lastError: 'Could not load sync status',
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          user.when(
            data: (SyncUser? value) {
              if (value == null) {
                return _SignInCard(
                  onSignIn: () =>
                      ref.read(syncControllerProvider.notifier).signIn(),
                );
              }
              return _SignedInCard(
                user: value,
                onSyncNow: () =>
                    ref.read(syncControllerProvider.notifier).syncNow(),
                onSignOut: () =>
                    ref.read(syncControllerProvider.notifier).signOut(),
              );
            },
            loading: () => const ShimmerCardSkeleton(),
            error: (Object error, _) => Text(
              'Could not load account: $error',
              style: AppTextStyles.bodySecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const _AttributionCard(),
        ],
      ),
    );
  }
}

class _AttributionCard extends StatelessWidget {
  const _AttributionCard();

  @override
  Widget build(BuildContext context) {
    return const Card(
      color: AppColors.card,
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('Metadata & Privacy', style: AppTextStyles.headline),
            SizedBox(height: AppSpacing.sm),
            Text(
              'This product uses the TMDB API but is not endorsed or certified by TMDB. Only title queries are sent to TMDB; your local video files, folders, and viewing history stay on this device.',
              style: AppTextStyles.bodySecondary,
            ),
            SizedBox(height: AppSpacing.xs),
            Text(
              'Personal star ratings are stored locally per profile and are not submitted to TMDB.',
              style: AppTextStyles.caption,
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.status});

  final SyncStatus status;

  @override
  Widget build(BuildContext context) {
    if (!status.enabled) {
      return const Card(
        color: AppColors.card,
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('Sync is off', style: AppTextStyles.headline),
              SizedBox(height: AppSpacing.sm),
              Text(
                'Your library, progress, and watchlist stay on this device only. To sync them across devices, create a Firebase project, enable Google sign-in and Firestore, and rebuild with sync enabled. See "Enable sync" in the README.',
                style: AppTextStyles.bodySecondary,
              ),
            ],
          ),
        ),
      );
    }
    return Card(
      color: AppColors.card,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(status.label, style: AppTextStyles.headline),
            const SizedBox(height: AppSpacing.sm),
            if (status.lastSyncAt != null)
              Text(
                'Last synced ${relativeDate(status.lastSyncAt!)}',
                style: AppTextStyles.bodySecondary,
              ),
            if (status.pendingCount > 0)
              Text(
                '${status.pendingCount} change${status.pendingCount == 1 ? '' : 's'} waiting to upload',
                style: AppTextStyles.bodySecondary,
              ),
            if (status.lastError != null)
              Text(status.lastError!, style: AppTextStyles.bodySecondary),
          ],
        ),
      ),
    );
  }
}

class _SignInCard extends StatelessWidget {
  const _SignInCard({required this.onSignIn});

  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.card,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text('Sync across devices', style: AppTextStyles.headline),
            const SizedBox(height: AppSpacing.sm),
            const Text(
              'Sign in with Google to sync watch progress, watchlist, and preferences to your other devices.',
              style: AppTextStyles.bodySecondary,
            ),
            const SizedBox(height: AppSpacing.md),
            ElevatedButton.icon(
              onPressed: onSignIn,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: AppColors.primaryText,
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
              ),
              icon: const Icon(Icons.account_circle, size: 18),
              label: const Text(
                'Sign in with Google',
                style: AppTextStyles.button,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SignedInCard extends StatelessWidget {
  const _SignedInCard({
    required this.user,
    required this.onSyncNow,
    required this.onSignOut,
  });

  final SyncUser user;
  final VoidCallback onSyncNow;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.card,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                CircleAvatar(
                  backgroundColor: AppColors.accent,
                  child: Text(
                    user.displayLabel.isEmpty
                        ? '?'
                        : user.displayLabel[0].toUpperCase(),
                    style: AppTextStyles.headline,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        user.displayLabel,
                        style: AppTextStyles.body,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        user.email,
                        style: AppTextStyles.caption,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: <Widget>[
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onSyncNow,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      foregroundColor: AppColors.primaryText,
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.md,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusMd,
                        ),
                      ),
                    ),
                    icon: const Icon(Icons.sync, size: 18),
                    label: const Text('Sync now', style: AppTextStyles.button),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onSignOut,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primaryText,
                      side: const BorderSide(color: AppColors.secondaryText),
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.md,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusMd,
                        ),
                      ),
                    ),
                    icon: const Icon(Icons.logout, size: 18),
                    label: const Text('Sign out', style: AppTextStyles.button),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
