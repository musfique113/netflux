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
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) => const _CreateProfileDialog(),
                  ),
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
                    onLongPress: () => showDialog<void>(
                      context: context,
                      builder: (_) => _ManageProfileDialog(profile: profile),
                    ),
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
                            onPressed: () => showDialog<void>(
                              context: context,
                              builder: (_) =>
                                  _ManageProfileDialog(profile: profile),
                            ),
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
}

class _CreateProfileDialog extends ConsumerStatefulWidget {
  const _CreateProfileDialog();

  @override
  ConsumerState<_CreateProfileDialog> createState() =>
      _CreateProfileDialogState();
}

class _CreateProfileDialogState extends ConsumerState<_CreateProfileDialog> {
  final TextEditingController _controller = TextEditingController();
  int _selectedColor = _profileColors.first;
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving) return;
    final String name = _controller.text.trim();
    if (name.isEmpty) return;
    setState(() => _saving = true);
    final UserProfile created = await ref
        .read(profileRepositoryProvider)
        .createProfile(name, colorHex: _selectedColor);
    ref.invalidate(profilesProvider);
    await ref.read(activeProfileIdProvider.notifier).select(created.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surface,
      title: const Text('Create Profile', style: AppTextStyles.headline),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            TextField(
              controller: _controller,
              autofocus: true,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              decoration: const InputDecoration(labelText: 'Profile name'),
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: _profileColors.map((int hex) {
                final bool active = hex == _selectedColor;
                return GestureDetector(
                  onTap: () => setState(() => _selectedColor = hex),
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
      ),
      actions: <Widget>[
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _saving ? null : _submit,
          child: const Text('Create'),
        ),
      ],
    );
  }
}

class _ManageProfileDialog extends ConsumerStatefulWidget {
  const _ManageProfileDialog({required this.profile});

  final UserProfile profile;

  @override
  ConsumerState<_ManageProfileDialog> createState() =>
      _ManageProfileDialogState();
}

class _ManageProfileDialogState extends ConsumerState<_ManageProfileDialog> {
  late final TextEditingController _controller;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.profile.name);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surface,
      title: Text(
        'Manage ${widget.profile.name}',
        style: AppTextStyles.headline,
      ),
      content: SingleChildScrollView(
        child: TextField(
          controller: _controller,
          decoration: const InputDecoration(labelText: 'Profile name'),
        ),
      ),
      actions: <Widget>[
        if (!widget.profile.isDefault && widget.profile.id != 1)
          TextButton(
            onPressed: _saving
                ? null
                : () async {
                    setState(() => _saving = true);
                    final int active = ref.read(activeProfileIdProvider);
                    await ref
                        .read(profileRepositoryProvider)
                        .deleteProfile(widget.profile.id);
                    if (active == widget.profile.id) {
                      await ref
                          .read(activeProfileIdProvider.notifier)
                          .select(1);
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
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _saving
              ? null
              : () async {
                  final String nextName = _controller.text.trim();
                  if (nextName.isEmpty) return;
                  setState(() => _saving = true);
                  await ref
                      .read(profileRepositoryProvider)
                      .renameProfile(widget.profile.id, nextName);
                  ref.invalidate(profilesProvider);
                  if (context.mounted) Navigator.of(context).pop();
                },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
