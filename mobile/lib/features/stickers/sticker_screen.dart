import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../models/content.dart';
import '../../widgets/thumbhash_image.dart';
import 'whatsapp_sticker_service.dart';

class StickerScreen extends ConsumerStatefulWidget {
  const StickerScreen({super.key, this.categoryId, this.collectionId});
  final int? categoryId;
  final int? collectionId;

  @override
  ConsumerState<StickerScreen> createState() => _StickerScreenState();
}

class _StickerScreenState extends ConsumerState<StickerScreen> {
  final List<StickerPackItem> _packs = [];
  String? _cursor;
  bool _loading = false;
  bool _hasMore = true;
  final _scroll = ScrollController();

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
      if (reset) {
        _packs.clear();
        _cursor = null;
        _hasMore = true;
      }
    });
    try {
      final page = await ref.read(contentRepositoryProvider).stickerPacks(
            category: widget.categoryId,
            collection: widget.collectionId,
            cursor: _cursor,
          );
      setState(() {
        _packs.addAll(page.items);
        _cursor = page.nextCursor;
        _hasMore = page.nextCursor != null;
      });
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
            SliverAppBar.medium(title: const Text('Sticker packs'), pinned: true),
            if (_packs.isEmpty && _loading)
              const SliverToBoxAdapter(child: _PackListSkeleton())
            else if (_packs.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  title: 'No sticker packs yet',
                  subtitle: 'Check back soon for new packs.',
                  icon: Icons.emoji_emotions_outlined,
                ),
              )
            else
              SliverList.separated(
                itemCount: _packs.length,
                separatorBuilder: (_, __) => const SizedBox(height: AppTheme.space12),
                itemBuilder: (_, i) => _StickerPackCard(pack: _packs[i]),
              ),
            if (_loading && _packs.isNotEmpty)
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

class _StickerPackCard extends ConsumerStatefulWidget {
  const _StickerPackCard({required this.pack});
  final StickerPackItem pack;

  @override
  ConsumerState<_StickerPackCard> createState() => _StickerPackCardState();
}

class _StickerPackCardState extends ConsumerState<_StickerPackCard> {
  bool _busy = false;

  Future<void> _addToWhatsapp() async {
    HapticFeedback.mediumImpact();
    setState(() => _busy = true);
    try {
      final repo = ref.read(contentRepositoryProvider);
      final service = WhatsappStickerService.instance;
      if (!await service.isWhatsappInstalled()) {
        throw const StickerValidationException('WhatsApp is not installed on this device.');
      }
      final fullPack = await repo.stickerPack(widget.pack.identifier);
      await service.addPack(fullPack);
      await repo.stickerPackAdded(widget.pack.identifier);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Added to WhatsApp!')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Couldn\'t add pack: $e')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.pack;
    final stickers = p.stickers.take(4).toList();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.space16),
      child: Container(
        padding: const EdgeInsets.all(AppTheme.space16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHigh,
          borderRadius: AppTheme.brCard,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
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
                      Text(p.name, style: Theme.of(context).textTheme.titleMedium),
                      Text('${p.publisher} · ${p.isAnimated ? "Animated" : "Static"}',
                          style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                FilledButton.icon(
                  onPressed: _busy ? null : _addToWhatsapp,
                  icon: _busy
                      ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.add),
                  label: const Text('WhatsApp'),
                ),
              ],
            ),
            if (stickers.isNotEmpty) ...[
              const SizedBox(height: AppTheme.space12),
              SizedBox(
                height: 72,
                child: Row(
                  children: [
                    for (final s in stickers)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(right: AppTheme.space8),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: ThumbhashImage(url: s.fileUrl),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PackListSkeleton extends StatelessWidget {
  const _PackListSkeleton();

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(AppTheme.space16),
        child: Column(
          children: const [
            ShimmerBlock(height: 140),
            SizedBox(height: AppTheme.space12),
            ShimmerBlock(height: 140),
            SizedBox(height: AppTheme.space12),
            ShimmerBlock(height: 140),
          ],
        ),
      );
}
