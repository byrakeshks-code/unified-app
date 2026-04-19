import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../models/content.dart';

class CategoryChips extends StatelessWidget {
  const CategoryChips({super.key, required this.categories});

  final List<CategoryEntity> categories;

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppTheme.space16, vertical: AppTheme.space8),
        separatorBuilder: (_, __) => const SizedBox(width: AppTheme.space8),
        itemCount: categories.length,
        itemBuilder: (context, i) {
          final c = categories[i];
          return ActionChip(
            label: Text(c.name),
            onPressed: () => context.push('/category/${c.id}?title=${Uri.encodeComponent(c.name)}'),
          );
        },
      ),
    );
  }
}
