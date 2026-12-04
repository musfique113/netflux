import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/user_profile.dart';
import '../providers/profile_providers.dart';

const List<int> _profileColors = <int>[
  0xFFE50914,
  0xFF2E7D32,
  0xFF1565C0,
  0xFF6A1B9A,
  0xFFEF6C00,
  0xFF00838F,
];

class ProfileSwitcherCard extends ConsumerWidget {
  const ProfileSwitcherCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<UserProfile>> profilesAsync = ref.watch(
      profilesProvider,
    );
    final int activeId = ref.watch(activeProfileIdProvider);

    return Card(
      color: AppColors.card,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                const Expanded(
                  child: Text('Local Profiles', style: AppTextStyles.headline),
                ),
                TextButton.icon(
                  onPressed: () => _showCreateDialog(context, ref),
                  icon: const Icon(Icons.person_add, size: 18),
                  label: const Text('New Profile'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            const Text(
              'Watch progress, history, personal ratings, and My List stay separate per profile on this device.',
              style: AppTextStyles.bodySecondary,
            ),
            const SizedBox(height: AppSpacing.md),
            profilesAsync.when(
              data: (List<UserProfile> profiles) => Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.md,
                children: profiles.map((UserProfile profile) {
                  final bool selected = profile.id == activeId;
                  return InkWell(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    onTap: () => ref
                        .read(activeProfileIdProvider.notifier)
                        .select(profile.id),
                    onLongPress: () => _showManageDialog(context, ref, profile),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.accent.withValues(alpha: 0.2)
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusMd,
                        ),
                        border: Border.all(
                          color: selected ? AppColors.accent : AppColors.card,
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          CircleAvatar(
                            radius: 14,
                            backgroundColor: Color(profile.colorHex),
                            child: Text(
                              profile.name.isEmpty
                                  ? '?'
                                  : profile.name[0].toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text(profile.name, style: AppTextStyles.body),
                          if (selected) ...<Widget>[
                            const SizedBox(width: AppSpacing.xs),
                            const Icon(
                              Icons.check_circle,
                              size: 16,
                              color: AppColors.accent,
                            ),
                          ],
                          const SizedBox(width: AppSpacing.xs),
                          IconButton(
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 24,
                              minHeight: 24,
                            ),
                            iconSize: 16,
                            tooltip: 'Manage ${profile.name}',
                            icon: const Icon(
                              Icons.edit,
                              color: AppColors.secondaryText,
                            ),
                            onPressed: () =>
                                _showManageDialog(context, ref, profile),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              loading: () => const Text(
                'Loading profiles…',
                style: AppTextStyles.bodySecondary,
              ),
              error: (_, _) => const Text(
                'Could not load local profiles.',
                style: AppTextStyles.bodySecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showCreateDialog(BuildContext context, WidgetRef ref) async {
    final TextEditingController controller = TextEditingController();
    int selectedColor = _profileColors.first;
    await showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return AlertDialog(
              backgroundColor: AppColors.surface,
              title: const Text(
                'Create Profile',
                style: AppTextStyles.headline,
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  TextField(
                    controller: controller,
                    autofocus: true,
                    decoration: const InputDecoration(
                      labelText: 'Profile name',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.sm,
                    children: _profileColors.map((int hex) {
                      final bool active = hex == selectedColor;
                      return GestureDetector(
                        onTap: () => setState(() => selectedColor = hex),
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: Color(hex),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: active ? Colors.white : Colors.transparent,
                              width: 2,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final String name = controller.text.trim();
                    if (name.isEmpty) return;
                    final UserProfile created = await ref
                        .read(profileRepositoryProvider)
                        .createProfile(name, colorHex: selectedColor);
                    ref.invalidate(profilesProvider);
                    await ref
                        .read(activeProfileIdProvider.notifier)
                        .select(created.id);
                    if (context.mounted) Navigator.of(context).pop();
                  },
                  child: const Text('Create'),
                ),
              ],
            );
          },
        );
      },
    );
    controller.dispose();
  }

  Future<void> _showManageDialog(
    BuildContext context,
    WidgetRef ref,
    UserProfile profile,
  ) async {
    final TextEditingController controller = TextEditingController(
      text: profile.name,
    );
    await showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: Text('Manage ${profile.name}', style: AppTextStyles.headline),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(labelText: 'Profile name'),
          ),
          actions: <Widget>[
            if (!profile.isDefault && profile.id != 1)
              TextButton(
                onPressed: () async {
                  final int active = ref.read(activeProfileIdProvider);
                  await ref
                      .read(profileRepositoryProvider)
                      .deleteProfile(profile.id);
                  if (active == profile.id) {
                    await ref.read(activeProfileIdProvider.notifier).select(1);
                  }
                  ref.invalidate(profilesProvider);
                  if (context.mounted) Navigator.of(context).pop();
                },
                child: const Text(
                  'Delete',
                  style: TextStyle(color: AppColors.accent),
                ),
              ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final String nextName = controller.text.trim();
                if (nextName.isEmpty) return;
                await ref
                    .read(profileRepositoryProvider)
                    .renameProfile(profile.id, nextName);
                ref.invalidate(profilesProvider);
                if (context.mounted) Navigator.of(context).pop();
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
    controller.dispose();
  }
}
