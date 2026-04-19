import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/providers.dart';

/// Heart toggle that persists into Hive and works offline. Items are keyed
/// by `$type:$id` (e.g. `video_template:42`), matching the LocalStore schema.
class FavoriteButton extends ConsumerWidget {
  const FavoriteButton({
    super.key,
    required this.type,
    required this.id,
    required this.snapshot,
    this.color,
  });

  final String type;
  final int id;
  final Map<String, dynamic> snapshot;
  final Color? color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoritesProvider);
    final isFav = favorites.any((m) => m['type'] == type && m['id'] == id);
    return IconButton(
      icon: Icon(
        isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
        color: color ?? (isFav ? Theme.of(context).colorScheme.error : null),
      ),
      tooltip: isFav ? 'Remove from favorites' : 'Add to favorites',
      onPressed: () async {
        HapticFeedback.lightImpact();
        await ref.read(favoritesProvider.notifier).toggle(type, id, snapshot);
      },
    );
  }
}
