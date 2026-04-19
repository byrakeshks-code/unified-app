import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../models/content.dart';
import '../../widgets/thumbhash_image.dart';

/// The shared "Category / Subcategory / Search result" screen described in
/// Section 3 of the plan. Shows a 3-section layout:
///   1. Top: horizontal video templates (first N + View All)
///   2. Middle: horizontal sticker packs (first N + View All)
///   3. Bottom: infinite vertical media grid
///
/// Used by both Category, Subcategory, and Search flows so results look
/// consistent everywhere.
class CategoryScreen extends ConsumerStatefulWidget {
  const CategoryScreen({super.key, this.categoryId, this.query, this.title});
  final int? categoryId;
  final String? query;
  final String? title;

  @override
  ConsumerState<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends ConsumerState<CategoryScreen> {
  List<VideoTemplateItem> _templates = const [];
  List<StickerPackItem> _packs = const [];
  final List<MediaItemEntity> _media = [];
  String? _mediaCursor;
  bool _initialLoading = true;
  bool _mediaLoading = false;
  bool _hasMore = true;
  final _scroll = ScrollController();
  Object? _error;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    _load();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _initialLoading = true;
      _error = null;
    });
    try {
      final repo = ref.read(contentRepositoryProvider);
      final sections = await repo.search(q: widget.query, category: widget.categoryId, limit: 5);
      _templates = sections.templates;
      _packs = sections.packs;

      _media.clear();
      _mediaCursor = null;
      _hasMore = true;
      final firstPage = await repo.media(
        category: widget.categoryId,
        q: widget.query,
        cursor: null,
      );
      _media.addAll(firstPage.items);
      _mediaCursor = firstPage.nextCursor;
      _hasMore = firstPage.nextCursor != null;
    } catch (e) {
      _error = e;
    } finally {
      if (mounted) setState(() => _initialLoading = false);
    }
  }

  Future<void> _loadMoreMedia() async {
    if (_mediaLoading || !_hasMore) return;
    setState(() => _mediaLoading = true);
    try {
      final page = await ref.read(contentRepositoryProvider).media(
            category: widget.categoryId,
            q: widget.query,
            cursor: _mediaCursor,
          );
      setState(() {
        _media.addAll(page.items);
        _mediaCursor = page.nextCursor;
        _hasMore = page.nextCursor != null;
      });
    } finally {
      if (mounted) setState(() => _mediaLoading = false);
    }
  }

  void _onScroll() {
    if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 600) {
      _loadMoreMedia();
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.title ?? (widget.query != null ? 'Results for "${widget.query}"' : 'Category');

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _load,
        child: CustomScrollView(
          controller: _scroll,
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          slivers: [
            SliverAppBar.medium(title: Text(title), pinned: true),
            if (_initialLoading)
              const SliverToBoxAdapter(child: _CategorySkeleton())
            else if (_error != null)
              SliverFillRemaining(
                hasScrollBody: false,
                child: ErrorRetry(onRetry: _load, message: _error.toString()),
              )
            else ...[
              _SectionHeader(
                title: 'Video templates',
                onViewAll: _templates.isEmpty ? null : () => context.go('/templates'),
              ),
              if (_templates.isEmpty)
                const SliverToBoxAdapter(child: _EmptyRail(label: 'No templates in this category'))
              else
                _TemplatesRow(templates: _templates),
              _SectionHeader(
                title: 'Sticker packs',
                onViewAll: _packs.isEmpty ? null : () => context.go('/stickers'),
              ),
              if (_packs.isEmpty)
                const SliverToBoxAdapter(child: _EmptyRail(label: 'No sticker packs in this category'))
              else
                _PacksRow(packs: _packs),
              const _SectionHeader(title: 'Media'),
              if (_media.isEmpty)
                const SliverToBoxAdapter(child: _EmptyRail(label: 'No media in this category'))
              else
                SliverPadding(
                  padding: const EdgeInsets.all(AppTheme.space8),
                  sliver: SliverGrid.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: AppTheme.space8,
                      mainAxisSpacing: AppTheme.space8,
                      childAspectRatio: 0.72,
                    ),
                    itemCount: _media.length,
                    itemBuilder: (_, i) {
                      final m = _media[i];
                      return ClipRRect(
                        borderRadius: AppTheme.brCard,
                        child: ThumbhashImage(
                          url: m.thumbUrl ?? m.mediumUrl ?? m.fileUrl,
                          blurhash: m.blurhash,
                        ),
                      );
                    },
                  ),
                ),
              if (_mediaLoading)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(AppTheme.space16),
                    child: Center(child: CircularProgressIndicator.adaptive()),
                  ),
                ),
            ],
            const SliverToBoxAdapter(child: SizedBox(height: 80)),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.onViewAll});
  final String title;
  final VoidCallback? onViewAll;

  @override
  Widget build(BuildContext context) => SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppTheme.space16, AppTheme.space16, AppTheme.space8, AppTheme.space4),
          child: Row(
            children: [
              Expanded(child: Text(title, style: Theme.of(context).textTheme.titleLarge)),
              if (onViewAll != null)
                TextButton(onPressed: onViewAll, child: const Text('View all')),
            ],
          ),
        ),
      );
}

class _TemplatesRow extends StatelessWidget {
  const _TemplatesRow({required this.templates});
  final List<VideoTemplateItem> templates;

  @override
  Widget build(BuildContext context) => SliverToBoxAdapter(
        child: SizedBox(
          height: 220,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: AppTheme.space16),
            scrollDirection: Axis.horizontal,
            itemCount: templates.length,
            separatorBuilder: (_, __) => const SizedBox(width: AppTheme.space12),
            itemBuilder: (_, i) {
              final t = templates[i];
              return InkWell(
                borderRadius: AppTheme.brCard,
                onTap: () => context.push('/render/${t.id}'),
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
          ),
        ),
      );
}

class _PacksRow extends StatelessWidget {
  const _PacksRow({required this.packs});
  final List<StickerPackItem> packs;

  @override
  Widget build(BuildContext context) => SliverToBoxAdapter(
        child: SizedBox(
          height: 130,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: AppTheme.space16),
            scrollDirection: Axis.horizontal,
            itemCount: packs.length,
            separatorBuilder: (_, __) => const SizedBox(width: AppTheme.space12),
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
                        width: 56, height: 56,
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
          ),
        ),
      );
}

class _EmptyRail extends StatelessWidget {
  const _EmptyRail({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppTheme.space16, vertical: AppTheme.space12),
        child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
      );
}

class _CategorySkeleton extends StatelessWidget {
  const _CategorySkeleton();

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(AppTheme.space16),
        child: Column(
          children: const [
            ShimmerBlock(height: 220),
            SizedBox(height: AppTheme.space16),
            ShimmerBlock(height: 130),
            SizedBox(height: AppTheme.space16),
            ShimmerBlock(height: 200),
          ],
        ),
      );
}
