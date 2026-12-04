import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../data/datasources/tmdb_remote_datasource.dart';
import '../providers/tmdb_key_providers.dart';

class TmdbKeyCard extends ConsumerStatefulWidget {
  const TmdbKeyCard({super.key});

  @override
  ConsumerState<TmdbKeyCard> createState() => _TmdbKeyCardState();
}

class _TmdbKeyCardState extends ConsumerState<TmdbKeyCard> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _keyController = TextEditingController();
  bool _busy = false;
  bool _obscured = true;
  String? _error;

  @override
  void dispose() {
    _keyController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(tmdbKeyProvider.notifier).save(_keyController.text);
      if (!mounted) return;
      _keyController.clear();
      setState(() => _obscured = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('TMDB key saved. Posters will refresh automatically.'),
        ),
      );
    } on TmdbNoKeyException {
      if (mounted) setState(() => _error = 'Enter your TMDB API key.');
    } on TmdbInvalidKeyException {
      if (mounted) {
        setState(
          () => _error = 'TMDB rejected this key. Use your API key (v3), not an access token.',
        );
      }
    } on TmdbException {
      if (mounted) {
        setState(
          () => _error =
              'Could not reach TMDB. Check your connection and try again.',
        );
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Could not save the key securely. Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _remove() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(tmdbKeyProvider.notifier).remove();
      if (!mounted) return;
      _keyController.clear();
      setState(() => _obscured = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Saved TMDB key removed from this device.'),
        ),
      );
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Could not remove the saved key. Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<String?> savedKey = ref.watch(tmdbKeyProvider);
    final bool hasSavedKey = savedKey.value?.isNotEmpty ?? false;
    final bool hasBuildKey = ref.watch(buildTimeTmdbKeyProvider).isNotEmpty;
    final bool enabled = !_busy && savedKey.hasValue && !savedKey.isLoading;
    return Card(
      color: AppColors.card,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text(
                'Movie artwork & metadata',
                style: AppTextStyles.headline,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                hasSavedKey
                    ? 'Your TMDB key is saved securely on this device.'
                    : hasBuildKey
                    ? 'Using the TMDB key included with this app. You can add your own below.'
                    : 'Add your TMDB API key to load movie posters, details, and search results. No sign-in required.',
                style: AppTextStyles.bodySecondary,
              ),
              const SizedBox(height: AppSpacing.sm),
              const Text(
                'Get your API key (v3) from themoviedb.org → Settings → API. Your saved key stays on this device and is never synced with your account.',
                style: AppTextStyles.caption,
              ),
              const SizedBox(height: AppSpacing.md),
              if (savedKey.hasError) ...<Widget>[
                const Text(
                  'Could not open secure storage.',
                  style: AppTextStyles.bodySecondary,
                ),
                TextButton(
                  onPressed: _busy
                      ? null
                      : () => ref.invalidate(tmdbKeyProvider),
                  child: const Text('Retry'),
                ),
              ],
              TextFormField(
                controller: _keyController,
                enabled: enabled,
                obscureText: _obscured,
                autocorrect: false,
                enableSuggestions: false,
                enableIMEPersonalizedLearning: false,
                keyboardType: TextInputType.visiblePassword,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) {
                  if (enabled) _save();
                },
                validator: (String? value) =>
                    value == null || value.trim().isEmpty
                    ? 'Enter your TMDB API key.'
                    : null,
                decoration: InputDecoration(
                  labelText: 'TMDB API key (v3)',
                  hintText: hasSavedKey
                      ? 'Enter a replacement key'
                      : 'Paste your API key',
                  suffixIcon: IconButton(
                    tooltip: _obscured
                        ? 'Show entered key'
                        : 'Hide entered key',
                    onPressed: enabled
                        ? () => setState(() => _obscured = !_obscured)
                        : null,
                    icon: Icon(
                      _obscured ? Icons.visibility : Icons.visibility_off,
                    ),
                  ),
                ),
              ),
              if (_error != null) ...<Widget>[
                const SizedBox(height: AppSpacing.sm),
                Semantics(
                  liveRegion: true,
                  child: Text(_error!, style: AppTextStyles.bodySecondary),
                ),
              ],
              if (_busy || savedKey.isLoading) ...<Widget>[
                const SizedBox(height: AppSpacing.md),
                const LinearProgressIndicator(),
              ],
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: <Widget>[
                  ElevatedButton.icon(
                    onPressed: enabled ? _save : null,
                    icon: const Icon(Icons.lock, size: 18),
                    label: Text(_busy ? 'Please wait…' : 'Validate & save'),
                  ),
                  if (hasSavedKey)
                    OutlinedButton(
                      onPressed: enabled ? _remove : null,
                      child: const Text('Remove saved key'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
