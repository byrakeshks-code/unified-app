import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../models/content.dart';
import '../../widgets/thumbhash_image.dart';
import '../categories/category_chips.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final home = ref.watch(homeProvider);
    final categories = ref.watch(categoriesProvider);

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(homeProvider),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          slivers: [
            SliverAppBar.medium(
              title: const Text('Unified Media'),
              pinned: true,
              actions: [
                IconButton(
                  icon: const Icon(Icons.search_rounded),
                  onPressed: () => context.push('/search'),
                ),
              ],
            ),
            SliverToBoxAdapter(
              child: categories.when(
                data: (list) => CategoryChips(categories: list),
                error: (_, __) => const SizedBox.shrink(),
                loading: () => const _ChipsSkeleton(),
              ),
            ),
            ...home.when(
              data: (data) => _buildHome(context, data),
              error: (err, _) => [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: ErrorRetry(
                    onRetry: () => ref.invalidate(homeProvider),
                    message: err.toString(),
                  ),
                ),
              ],
              loading: () => const [
                SliverToBoxAdapter(child: _HomeSkeleton()),
              ],
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 80)),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildHome(BuildContext context, Map<String, dynamic> data) {
    final featured = ((data['featured_collections'] as List?) ?? const [])
        .map((e) => CollectionEntity.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final templates = ((data['new_video_templates'] as List?) ?? const [])
        .map((e) => VideoTemplateItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final media = ((data['new_media'] as List?) ?? const [])
        .map((e) => MediaItemEntity.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final packs = ((data['new_sticker_packs'] as List?) ?? const [])
        .map((e) => StickerPackItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();

    return [
      if (featured.isNotEmpty) _FeaturedCarousel(collections: featured),
      _RailHeader(
        title: 'Trending templates',
        onViewAll: () => context.go('/templates'),
      ),
      _TemplatesRail(templates: templates),
      _RailHeader(title: 'Sticker packs', onViewAll: () => context.go('/stickers')),
      _StickersRail(packs: packs),
      _RailHeader(title: 'New media', onViewAll: () => context.go('/media')),
      _MediaGrid(media: media),
    ];
  }
}

class _FeaturedCarousel extends StatelessWidget {
  const _FeaturedCarousel({required this.collections});
  final List<CollectionEntity> collections;

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: SizedBox(
        height: 180,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: AppTheme.space16),
          scrollDirection: Axis.horizontal,
          itemBuilder: (_, i) {
            final c = collections[i];
            return InkWell(
              borderRadius: AppTheme.brCard,
              onTap: () => {},
              child: Container(
                width: 300,
                decoration: BoxDecoration(borderRadius: AppTheme.brCard),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ThumbhashImage(url: c.coverImageUrl),
                    DecoratedBox(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Colors.black87],
                        ),
                      ),
                    ),
                    Positioned(
                      left: AppTheme.space16,
                      right: AppTheme.space16,
                      bottom: AppTheme.space16,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (c.isFeatured)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.primary,
                                borderRadius: AppTheme.brPill,
                              ),
                              child: Text(
                                'FEATURED',
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.onPrimary,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1,
                                ),
                              ),
                            ),
                          const SizedBox(height: AppTheme.space8),
                          Text(
                            c.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
          separatorBuilder: (_, __) => const SizedBox(width: AppTheme.space12),
          itemCount: collections.length,
        ),
      ),
    );
  }
}

class _RailHeader extends StatelessWidget {
  const _RailHeader({required this.title, required this.onViewAll});
  final String title;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppTheme.space16, AppTheme.space24, AppTheme.space8, AppTheme.space8),
        child: Row(
          children: [
            Expanded(
              child: Text(title, style: Theme.of(context).textTheme.titleLarge),
            ),
            TextButton(onPressed: onViewAll, child: const Text('View all')),
          ],
        ),
      ),
    );
  }
}

class _TemplatesRail extends StatelessWidget {
  const _TemplatesRail({required this.templates});
  final List<VideoTemplateItem> templates;

  @override
  Widget build(BuildContext context) {
    if (templates.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.space16),
          child: ShimmerBlock(height: 200),
        ),
      );
    }
    return SliverToBoxAdapter(
      child: SizedBox(
        height: 220,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: AppTheme.space16),
          scrollDirection: Axis.horizontal,
          itemBuilder: (_, i) {
            final t = templates[i];
            return InkWell(
              borderRadius: AppTheme.brCard,
              onTap: () => Navigator.of(context).pushNamed('/templates'),
              child: SizedBox(
                width: 140,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: AppTheme.brCard,
                        child: ThumbhashImage(url: t.thumbnailUrl, blurhash: t.blurhash),
                      ),
                    ),
                    const SizedBox(height: AppTheme.space8),
                    Text(t.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleSmall),
                    Text('${t.photoSlots} photos · ${t.durationSec}s', style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
            );
          },
          separatorBuilder: (_, __) => const SizedBox(width: AppTheme.space12),
          itemCount: templates.length,
        ),
      ),
    );
  }
}

class _StickersRail extends StatelessWidget {
  const _StickersRail({required this.packs});
  final List<StickerPackItem> packs;

  @override
  Widget build(BuildContext context) {
    if (packs.isEmpty) {
      return const SliverToBoxAdapter(child: SizedBox(height: 140));
    }
    return SliverToBoxAdapter(
      child: SizedBox(
        height: 130,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: AppTheme.space16),
          scrollDirection: Axis.horizontal,
          itemBuilder: (_, i) {
            final p = packs[i];
            return Container(
              width: 220,
              padding: const EdgeInsets.all(AppTheme.space12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHigh,
                borderRadius: AppTheme.brCard,
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      width: 56,
                      height: 56,
                      child: ThumbhashImage(url: p.trayIconUrl, blurhash: p.blurhash),
                    ),
                  ),
                  const SizedBox(width: AppTheme.space12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleSmall),
                        Text(p.isAnimated ? 'Animated' : 'Static', style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
          separatorBuilder: (_, __) => const SizedBox(width: AppTheme.space12),
          itemCount: packs.length,
        ),
      ),
    );
  }
}

class _MediaGrid extends StatelessWidget {
  const _MediaGrid({required this.media});
  final List<MediaItemEntity> media;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.all(AppTheme.space16),
      sliver: SliverGrid.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: AppTheme.space8,
          crossAxisSpacing: AppTheme.space8,
          childAspectRatio: 0.72,
        ),
        itemCount: media.length,
        itemBuilder: (_, i) {
          final m = media[i];
          return ClipRRect(
            borderRadius: AppTheme.brCard,
            child: ThumbhashImage(url: m.thumbUrl ?? m.mediumUrl ?? m.fileUrl, blurhash: m.blurhash),
          );
        },
      ),
    );
  }
}

class _ChipsSkeleton extends StatelessWidget {
  const _ChipsSkeleton();

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 44,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: AppTheme.space16, vertical: AppTheme.space8),
          separatorBuilder: (_, __) => const SizedBox(width: AppTheme.space8),
          itemCount: 6,
          itemBuilder: (_, __) => const ShimmerBlock(width: 90, height: 32),
        ),
      );
}

class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(AppTheme.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            ShimmerBlock(height: 180),
            SizedBox(height: AppTheme.space16),
            ShimmerBlock(height: 220),
            SizedBox(height: AppTheme.space16),
            ShimmerBlock(height: 140),
          ],
        ),
      );
}
