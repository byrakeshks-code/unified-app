import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../models/content.dart';

/// Shown once on first launch. Captures preferred categories so Home can be
/// personalized immediately. Writes to LocalStore and syncs to the device
/// preferences endpoint.
class PreferencesOnboarding extends ConsumerStatefulWidget {
  const PreferencesOnboarding({super.key, required this.onDone});
  final VoidCallback onDone;

  @override
  ConsumerState<PreferencesOnboarding> createState() => _PreferencesOnboardingState();
}

class _PreferencesOnboardingState extends ConsumerState<PreferencesOnboarding> {
  final Set<int> _selected = {};

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider);
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppTheme.space24, AppTheme.space24, AppTheme.space24, AppTheme.space8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('What are you into?', style: theme.textTheme.headlineMedium),
                  const SizedBox(height: AppTheme.space8),
                  Text(
                    'Pick a few topics so we can tailor your Home feed. You can change this later in Settings.',
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            Expanded(
              child: categories.when(
                data: (cats) {
                  final flat = <CategoryEntity>[];
                  for (final c in cats) {
                    flat.add(c);
                    flat.addAll(c.children);
                  }
                  return SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: AppTheme.space16),
                    child: Wrap(
                      spacing: AppTheme.space8,
                      runSpacing: AppTheme.space8,
                      children: [
                        for (final c in flat)
                          FilterChip(
                            label: Text(c.name),
                            selected: _selected.contains(c.id),
                            onSelected: (v) {
                              HapticFeedback.selectionClick();
                              setState(() {
                                v ? _selected.add(c.id) : _selected.remove(c.id);
                              });
                            },
                          ),
                      ],
                    ),
                  );
                },
                error: (e, _) => Center(child: Text('Could not load categories: $e')),
                loading: () => const Center(child: CircularProgressIndicator.adaptive()),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.space16),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _finish,
                        child: const Text('Skip'),
                      ),
                    ),
                    const SizedBox(width: AppTheme.space12),
                    Expanded(
                      flex: 2,
                      child: FilledButton(
                        onPressed: _selected.isEmpty ? null : _finish,
                        child: Text(_selected.isEmpty ? 'Pick a few' : 'Continue (${_selected.length})'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _finish() async {
    final prefs = ref.read(preferencesProvider);
    await ref.read(preferencesProvider.notifier).update({
      ...prefs,
      'categories': _selected.toList(),
      'onboarded_at': DateTime.now().toIso8601String(),
    });
    widget.onDone();
  }
}
