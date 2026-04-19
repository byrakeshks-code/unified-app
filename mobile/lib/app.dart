import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/theme/app_theme.dart';
import 'features/categories/category_screen.dart';
import 'features/home/home_screen.dart';
import 'core/providers.dart';
import 'features/media/media_screen.dart';
import 'features/onboarding/preferences_onboarding.dart';
import 'features/render/render_flow.dart';
import 'features/search/search_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/stickers/sticker_screen.dart';
import 'features/video_templates/video_feed_screen.dart';
import 'widgets/shell_scaffold.dart';

class UnifiedMediaApp extends ConsumerWidget {
  const UnifiedMediaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(preferencesProvider);
    final onboarded = prefs['onboarded_at'] != null;

    final router = GoRouter(
      initialLocation: onboarded ? '/home' : '/onboarding',
      routes: [
        ShellRoute(
          builder: (context, state, child) => ShellScaffold(child: child),
          routes: [
            GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
            GoRoute(path: '/templates', builder: (_, __) => const VideoFeedScreen()),
            GoRoute(path: '/media', builder: (_, __) => const MediaScreen()),
            GoRoute(path: '/stickers', builder: (_, __) => const StickerScreen()),
            GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
          ],
        ),
        GoRoute(
          path: '/category/:id',
          builder: (_, s) => CategoryScreen(
            categoryId: int.parse(s.pathParameters['id']!),
            title: s.uri.queryParameters['title'],
          ),
        ),
        GoRoute(
          path: '/search',
          builder: (_, s) => SearchScreen(initialQuery: s.uri.queryParameters['q']),
        ),
        GoRoute(
          path: '/render/:id',
          builder: (_, s) => RenderFlow(templateId: int.parse(s.pathParameters['id']!)),
        ),
        GoRoute(
          path: '/onboarding',
          builder: (ctx, __) => PreferencesOnboarding(onDone: () => ctx.go('/home')),
        ),
      ],
    );

    return MaterialApp.router(
      title: 'Unified Media',
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(1.0)),
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.dark.copyWith(statusBarColor: Colors.transparent),
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    );
  }
}
