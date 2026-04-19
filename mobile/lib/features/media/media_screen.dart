import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../models/content.dart';
import '../../widgets/thumbhash_image.dart';

class MediaScreen extends ConsumerStatefulWidget {
  const MediaScreen({super.key, this.categoryId, this.collectionId, this.query});
  final int? categoryId;
  final int? collectionId;
  final String? query;

  @override
  ConsumerState<MediaScreen> createState() => _MediaScreenState();
}

class _MediaScreenState extends ConsumerState<MediaScreen> {
  final List<MediaItemEntity> _items = [];
  String? _cursor;
  String? _kind;
  bool _loading = false;
  bool _hasMore = true;
  final _scroll = ScrollController();
  Object? _error;

  static const _kinds = [
    (label: 'All', value: null),
    (label: 'Images', value: 'image'),
    (label: 'Videos', value: 'video'),
    (label: 'GIFs', value: 'gif'),
    (label: 'Text', value: 'text_card'),
  ];

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    _load(reset: true);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load({bool reset = false}) async {
    if (_loading) return;
    if (!reset && !_hasMore) return;
    setState(() {
      _loading = true;
      _error = null;
      if (reset) {
        _items.clear();
        _cursor = null;
        _hasMore = true;
      }
    });
    try {
      final page = await ref.read(contentRepositoryProvider).media(
            kind: _kind,
            category: widget.categoryId,
            collection: widget.collectionId,
            q: widget.query,
            cursor: _cursor,
          );
      setState(() {
        _items.addAll(page.items);
        _cursor = page.nextCursor;
        _hasMore = page.nextCursor != null;
      });
    } catch (e) {
      setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _onScroll() {
    if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 600) {
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => _load(reset: true),
        child: CustomScrollView(
          controller: _scroll,
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          slivers: [
            SliverAppBar.medium(title: const Text('Media'), pinned: true),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 52,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: AppTheme.space16, vertical: AppTheme.space8),
                  separatorBuilder: (_, __) => const SizedBox(width: AppTheme.space8),
                  itemCount: _kinds.length,
                  itemBuilder: (_, i) {
                    final k = _kinds[i];
                    final selected = _kind == k.value;
                    return ChoiceChip(
                      label: Text(k.label),
                      selected: selected,
                      onSelected: (_) {
                        setState(() => _kind = k.value);
                        _load(reset: true);
                      },
                    );
                  },
                ),
              ),
            ),
            if (_error != null && _items.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: ErrorRetry(onRetry: () => _load(reset: true)),
              )
            else if (_items.isEmpty && _loading)
              const SliverToBoxAdapter(child: _MediaGridSkeleton())
            else if (_items.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(title: 'Nothing here yet', subtitle: 'Try a different filter.'),
              )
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
                  itemCount: _items.length,
                  itemBuilder: (_, i) {
                    final m = _items[i];
                    return ClipRRect(
                      borderRadius: AppTheme.brCard,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          ThumbhashImage(
                            url: m.thumbUrl ?? m.mediumUrl ?? m.fileUrl,
                            blurhash: m.blurhash,
                          ),
                          if (m.kind == MediaKind.video)
                            const Positioned(
                              right: 6, bottom: 6,
                              child: Icon(Icons.play_circle_rounded, color: Colors.white, size: 24),
                            ),
                          if (m.kind == MediaKind.gif)
                            const Positioned(
                              left: 6, top: 6,
                              child: _BadgePill(label: 'GIF'),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            if (_loading && _items.isNotEmpty)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(AppTheme.space16),
                  child: Center(child: CircularProgressIndicator.adaptive()),
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 80)),
          ],
        ),
      ),
    );
  }
}

class _BadgePill extends StatelessWidget {
  const _BadgePill({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
      );
}

class _MediaGridSkeleton extends StatelessWidget {
  const _MediaGridSkeleton();

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(AppTheme.space8),
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: AppTheme.space8,
            mainAxisSpacing: AppTheme.space8,
            childAspectRatio: 0.72,
          ),
          itemCount: 12,
          itemBuilder: (_, __) => const ShimmerBlock(height: 150),
        ),
      );
}
