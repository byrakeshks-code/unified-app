import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_blurhash/flutter_blurhash.dart';

import '../core/theme/app_theme.dart';

/// Progressive network image that shows a blurhash placeholder first, then
/// cross-fades into the network image. Meets the "Skeletons not spinners"
/// rule from the plan.
class ThumbhashImage extends StatelessWidget {
  const ThumbhashImage({
    super.key,
    required this.url,
    this.blurhash,
    this.fit = BoxFit.cover,
    this.aspectRatio,
    this.radius,
  });

  final String? url;
  final String? blurhash;
  final BoxFit fit;
  final double? aspectRatio;
  final BorderRadius? radius;

  @override
  Widget build(BuildContext context) {
    Widget child = _body(context);
    if (radius != null) child = ClipRRect(borderRadius: radius!, child: child);
    if (aspectRatio != null) child = AspectRatio(aspectRatio: aspectRatio!, child: child);
    return child;
  }

  Widget _body(BuildContext context) {
    final placeholder = blurhash != null && blurhash!.isNotEmpty
        ? BlurHash(hash: blurhash!, imageFit: fit)
        : Container(color: Theme.of(context).colorScheme.surfaceContainerHigh);

    if (url == null || url!.isEmpty) return placeholder;

    return CachedNetworkImage(
      imageUrl: url!,
      fit: fit,
      fadeInDuration: const Duration(milliseconds: 220),
      fadeOutDuration: const Duration(milliseconds: 120),
      placeholder: (_, __) => placeholder,
      errorWidget: (_, __, ___) => Container(
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        child: const Center(child: Icon(Icons.image_not_supported_outlined)),
      ),
    );
  }
}

class ShimmerBlock extends StatelessWidget {
  const ShimmerBlock({super.key, this.height = 100, this.width = double.infinity, this.radius});
  final double height;
  final double width;
  final BorderRadius? radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        borderRadius: radius ?? AppTheme.brCard,
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.title, this.subtitle, this.icon = Icons.auto_awesome_outlined, this.action});
  final String title;
  final String? subtitle;
  final IconData icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.space24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(AppTheme.space16),
              decoration: BoxDecoration(color: cs.primaryContainer, shape: BoxShape.circle),
              child: Icon(icon, color: cs.onPrimaryContainer, size: 32),
            ),
            const SizedBox(height: AppTheme.space16),
            Text(title, style: Theme.of(context).textTheme.titleLarge, textAlign: TextAlign.center),
            if (subtitle != null) ...[
              const SizedBox(height: AppTheme.space8),
              Text(subtitle!, style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
            ],
            if (action != null) ...[
              const SizedBox(height: AppTheme.space16),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}

class ErrorRetry extends StatelessWidget {
  const ErrorRetry({super.key, required this.onRetry, this.message});
  final VoidCallback onRetry;
  final String? message;

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      title: 'Something went sideways',
      subtitle: message ?? 'Check your connection and try again.',
      icon: Icons.wifi_off_rounded,
      action: FilledButton.tonal(onPressed: onRetry, child: const Text('Retry')),
    );
  }
}
