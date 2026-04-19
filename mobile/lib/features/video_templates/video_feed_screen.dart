import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';

import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../models/content.dart';
import '../../widgets/thumbhash_image.dart';

/// Shorts-style vertical PageView as described in the plan.
///
/// Preloads the next template one page ahead and disposes controllers for
/// pages more than 1 away, so memory stays bounded.
class VideoFeedScreen extends ConsumerStatefulWidget {
  const VideoFeedScreen({super.key});

  @override
  ConsumerState<VideoFeedScreen> createState() => _VideoFeedScreenState();
}

class _VideoFeedScreenState extends ConsumerState<VideoFeedScreen> {
  final PageController _pager = PageController();
  final List<VideoTemplateItem> _items = [];
  final Map<int, VideoPlayerController> _controllers = {};
  String? _cursor;
  bool _loading = false;
  bool _hasMore = true;
  bool _muted = true;
  int _currentIndex = 0;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _pager.dispose();
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      final page = await ref.read(contentRepositoryProvider).videoTemplates(cursor: _cursor);
      setState(() {
        _items.addAll(page.items);
        _cursor = page.nextCursor;
        _hasMore = page.nextCursor != null;
      });
      _primeControllers();
    } catch (e) {
      setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _primeControllers() {
    for (final i in [_currentIndex, _currentIndex + 1]) {
      if (i < 0 || i >= _items.length) continue;
      final t = _items[i];
      if (t.previewVideoUrl == null || t.previewVideoUrl!.isEmpty) continue;
      _controllers.putIfAbsent(i, () {
        final c = VideoPlayerController.networkUrl(Uri.parse(t.previewVideoUrl!))
          ..setLooping(true)
          ..setVolume(_muted ? 0 : 1);
        c.initialize().then((_) {
          if (!mounted) return;
          if (i == _currentIndex) c.play();
          setState(() {});
        }).catchError((_) {});
        return c;
      });
    }
    _controllers.removeWhere((i, c) {
      final keep = (i - _currentIndex).abs() <= 1;
      if (!keep) c.dispose();
      return !keep;
    });
  }

  void _onPageChanged(int i) {
    HapticFeedback.selectionClick();
    final prev = _controllers[_currentIndex];
    prev?.pause();
    setState(() => _currentIndex = i);
    _primeControllers();
    final cur = _controllers[i];
    cur?.play();

    if (i >= _items.length - 3 && _hasMore) {
      _load();
    }
  }

  void _toggleMute() {
    setState(() => _muted = !_muted);
    for (final c in _controllers.values) {
      c.setVolume(_muted ? 0 : 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_items.isEmpty && _loading) {
      return const Scaffold(backgroundColor: Colors.black, body: Center(child: CircularProgressIndicator()));
    }
    if (_items.isEmpty && _error != null) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: ErrorRetry(onRetry: _load, message: _error.toString()),
      );
    }
    if (_items.isEmpty) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: EmptyState(title: 'No templates yet', icon: Icons.play_circle_outline),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      body: PageView.builder(
        controller: _pager,
        scrollDirection: Axis.vertical,
        onPageChanged: _onPageChanged,
        itemCount: _items.length,
        itemBuilder: (_, i) => _TemplatePage(
          template: _items[i],
          controller: _controllers[i],
          muted: _muted,
          onMuteToggle: _toggleMute,
          onUse: () => context.push('/render/${_items[i].id}'),
        ),
      ),
    );
  }
}

class _TemplatePage extends StatelessWidget {
  const _TemplatePage({
    required this.template,
    required this.controller,
    required this.muted,
    required this.onMuteToggle,
    required this.onUse,
  });

  final VideoTemplateItem template;
  final VideoPlayerController? controller;
  final bool muted;
  final VoidCallback onMuteToggle;
  final VoidCallback onUse;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (template.thumbnailUrl != null)
          ThumbhashImage(url: template.thumbnailUrl, blurhash: template.blurhash),
        if (controller != null && controller!.value.isInitialized)
          FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              width: controller!.value.size.width,
              height: controller!.value.size.height,
              child: VideoPlayer(controller!),
            ),
          ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.center,
              end: Alignment.bottomCenter,
              colors: [Colors.transparent, Colors.black87],
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppTheme.space16),
            child: Align(
              alignment: Alignment.topRight,
              child: IconButton.filledTonal(
                icon: Icon(muted ? Icons.volume_off_rounded : Icons.volume_up_rounded),
                onPressed: onMuteToggle,
              ),
            ),
          ),
        ),
        Positioned(
          left: AppTheme.space16,
          right: AppTheme.space16,
          bottom: 120,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                template.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: AppTheme.space4),
              Text(
                '${template.photoSlots} photos · ${template.durationSec}s${template.hasAudio ? " · music" : ""}',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.82)),
              ),
              const SizedBox(height: AppTheme.space16),
              FilledButton.icon(
                onPressed: onUse,
                icon: const Icon(Icons.auto_awesome_rounded),
                label: const Text('Use this template'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
