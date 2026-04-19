import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/providers.dart';
import '../../core/storage/local_store.dart';
import '../../core/theme/app_theme.dart';
import '../../models/content.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoritesProvider);
    final downloads = ref.watch(downloadsProvider);
    final prefs = ref.watch(preferencesProvider);
    final categories = ref.watch(categoriesProvider);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          const SliverAppBar.medium(title: Text('You'), pinned: true),
          SliverList(
            delegate: SliverChildListDelegate([
              _StatTile(
                title: 'Favorites',
                value: favorites.length.toString(),
                icon: Icons.favorite_rounded,
              ),
              _StatTile(
                title: 'Downloads',
                value: downloads.length.toString(),
                icon: Icons.download_rounded,
              ),
              const Divider(height: 1),
              _Section(title: 'Preferred categories', subtitle: 'We\'ll personalize Home for you.'),
              categories.when(
                data: (cats) => _PreferredCategoriesEditor(
                  all: cats,
                  selected: ((prefs['categories'] as List?) ?? const []).map((e) => (e as num).toInt()).toSet(),
                  onChanged: (ids) {
                    ref.read(preferencesProvider.notifier).update({
                      ...prefs,
                      'categories': ids.toList(),
                    });
                  },
                ),
                error: (_, __) => const SizedBox.shrink(),
                loading: () => const Padding(
                  padding: EdgeInsets.all(AppTheme.space16),
                  child: LinearProgressIndicator(),
                ),
              ),
              const Divider(height: 1),
              _Section(title: 'Backup & restore'),
              ListTile(
                leading: const Icon(Icons.upload_rounded),
                title: const Text('Export backup JSON'),
                subtitle: const Text('Favorites, downloads, and preferences.'),
                onTap: () => _export(context, ref.read(localStoreProvider)),
              ),
              ListTile(
                leading: const Icon(Icons.file_open_outlined),
                title: const Text('Import backup JSON'),
                subtitle: const Text('Pick a .json backup exported from this app.'),
                onTap: () => _import(context, ref),
              ),
              ListTile(
                leading: const Icon(Icons.delete_sweep_rounded),
                title: const Text('Clear cache'),
                subtitle: const Text('Removes cached renders, keeps favorites.'),
                onTap: () async {
                  await ref.read(localStoreProvider).clearCache();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cache cleared')));
                },
              ),
              const Divider(height: 1),
              _Section(title: 'About'),
              const ListTile(title: Text('Unified Media App'), subtitle: Text('v1.0.0')),
              const SizedBox(height: 80),
            ]),
          ),
        ],
      ),
    );
  }

  Future<void> _export(BuildContext context, LocalStore store) async {
    final dir = await getTemporaryDirectory();
    final file = File(p.join(dir.path, 'unified-media-backup-${DateTime.now().millisecondsSinceEpoch}.json'));
    await file.writeAsString(const JsonEncoder.withIndent('  ').convert(store.export()));
    await Share.shareXFiles([XFile(file.path)], text: 'Unified Media App backup');
  }

  Future<void> _import(BuildContext context, WidgetRef ref) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['json'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;

    try {
      final bytes = result.files.single.bytes;
      final path = result.files.single.path;
      final contents = bytes != null ? utf8.decode(bytes) : await File(path!).readAsString();
      final data = jsonDecode(contents);
      if (data is! Map) throw const FormatException('Backup is not a JSON object');
      await ref.read(localStoreProvider).import(Map<String, dynamic>.from(data));
      ref.read(favoritesProvider.notifier).reload();
      ref.read(downloadsProvider.notifier).reload();
      ref.read(preferencesProvider.notifier).reload();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Backup imported')));
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Import failed: $e')));
    }
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, this.subtitle});
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(AppTheme.space16, AppTheme.space16, AppTheme.space16, AppTheme.space8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            if (subtitle != null) Text(subtitle!, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      );
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.title, required this.value, required this.icon});
  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => ListTile(
        leading: Icon(icon),
        title: Text(title),
        trailing: Text(value, style: Theme.of(context).textTheme.titleLarge),
      );
}

class _PreferredCategoriesEditor extends StatelessWidget {
  const _PreferredCategoriesEditor({
    required this.all,
    required this.selected,
    required this.onChanged,
  });

  final List<CategoryEntity> all;
  final Set<int> selected;
  final ValueChanged<Set<int>> onChanged;

  @override
  Widget build(BuildContext context) {
    final flat = <CategoryEntity>[];
    for (final c in all) {
      flat.add(c);
      flat.addAll(c.children);
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.space16, vertical: AppTheme.space8),
      child: Wrap(
        spacing: AppTheme.space8,
        runSpacing: AppTheme.space8,
        children: [
          for (final c in flat)
            FilterChip(
              label: Text(c.name),
              selected: selected.contains(c.id),
              onSelected: (v) {
                final next = Set<int>.from(selected);
                v ? next.add(c.id) : next.remove(c.id);
                onChanged(next);
              },
            ),
        ],
      ),
    );
  }
}
