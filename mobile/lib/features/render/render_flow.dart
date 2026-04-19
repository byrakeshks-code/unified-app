import 'dart:async';
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gal/gal.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../models/content.dart';
import 'ffmpeg_render.dart';
import 'template_bundle.dart';

enum _Stage { loadingTemplate, loadingBundle, pickingPhotos, rendering, done, error }

class RenderFlow extends ConsumerStatefulWidget {
  const RenderFlow({super.key, required this.templateId});
  final int templateId;

  @override
  ConsumerState<RenderFlow> createState() => _RenderFlowState();
}

class _RenderFlowState extends ConsumerState<RenderFlow> {
  _Stage _stage = _Stage.loadingTemplate;
  VideoTemplateItem? _template;
  TemplateBundle? _bundle;
  double _downloadProgress = 0;
  double _renderProgress = 0;
  List<File> _photos = [];
  File? _output;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    try {
      final api = ref.read(apiClientProvider);

      setState(() => _stage = _Stage.loadingTemplate);
      final r = await api.getJson('/video-templates/${widget.templateId}');
      _template = VideoTemplateItem.fromJson(Map<String, dynamic>.from(r['data'] as Map));

      setState(() => _stage = _Stage.loadingBundle);
      final downloader = TemplateBundleDownloader(api);
      _bundle = await downloader.fetch(
        widget.templateId,
        onProgress: (p) => setState(() => _downloadProgress = p.clamp(0.0, 1.0)),
      );

      setState(() => _stage = _Stage.pickingPhotos);
      await _pickAndCropPhotos();
    } catch (e) {
      setState(() {
        _error = e;
        _stage = _Stage.error;
      });
    }
  }

  Future<void> _pickAndCropPhotos() async {
    final timeline = _bundle!.timeline;
    final picker = ImagePicker();
    final rawFiles = await picker.pickMultiImage(imageQuality: 92);
    if (rawFiles.length < timeline.photoSlots.length) {
      throw StateError('Please pick ${timeline.photoSlots.length} photos.');
    }
    final selected = rawFiles.take(timeline.photoSlots.length).toList();
    final cropped = <File>[];
    final cropper = ImageCropper();
    for (int i = 0; i < selected.length; i++) {
      final slot = timeline.photoSlots[i];
      final result = await cropper.cropImage(
        sourcePath: selected[i].path,
        aspectRatio: CropAspectRatio(ratioX: slot.box[2].toDouble(), ratioY: slot.box[3].toDouble()),
        uiSettings: [
          AndroidUiSettings(toolbarTitle: 'Crop photo ${i + 1}/${selected.length}'),
          IOSUiSettings(title: 'Crop photo ${i + 1}/${selected.length}'),
        ],
      );
      if (result == null) throw StateError('Cancelled');
      cropped.add(File(result.path));
    }
    _photos = cropped;
    await _render();
  }

  Future<void> _render() async {
    setState(() => _stage = _Stage.rendering);

    // Low-RAM guardrails: cap output resolution on devices <4GB.
    int? maxW;
    int? maxH;
    try {
      final plugin = DeviceInfoPlugin();
      if (Platform.isAndroid) {
        final a = await plugin.androidInfo;
        final ramMb = a.systemFeatures.contains('ram.low') ? 2048 : 8192;
        if (ramMb < 4096) {
          maxW = 720;
          maxH = 1280;
        }
      }
    } catch (_) {}

    final renderer = FfmpegRenderer();
    final output = await renderer.render(
      bundle: _bundle!,
      photos: _photos,
      maxWidth: maxW,
      maxHeight: maxH,
      onProgress: (p) => setState(() => _renderProgress = p.clamp(0.0, 1.0)),
    );

    _output = output;
    try {
      await Gal.putVideo(output.path);
    } catch (_) {}

    await ref.read(localStoreProvider).recordRender({
      'template_id': widget.templateId,
      'template_title': _template?.title,
      'output_path': output.path,
      'created_at': DateTime.now().toIso8601String(),
    });

    // Fire analytics event (fire-and-forget).
    unawaited(ref.read(contentRepositoryProvider).postEvent(
          'template.render',
          subjectType: 'video_template',
          subjectId: widget.templateId,
        ));

    HapticFeedback.mediumImpact();
    setState(() => _stage = _Stage.done);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create video')),
      body: Padding(
        padding: const EdgeInsets.all(AppTheme.space24),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 240),
          child: _body(),
        ),
      ),
    );
  }

  Widget _body() {
    switch (_stage) {
      case _Stage.loadingTemplate:
        return const _Status(title: 'Fetching template…', icon: Icons.description_outlined);
      case _Stage.loadingBundle:
        return _Status(
          title: 'Downloading assets',
          subtitle: 'Preparing the bundle for on-device rendering.',
          progress: _downloadProgress,
          icon: Icons.cloud_download_outlined,
        );
      case _Stage.pickingPhotos:
        return const _Status(title: 'Pick your photos', icon: Icons.photo_library_outlined);
      case _Stage.rendering:
        return _Status(
          title: 'Rendering…',
          subtitle: 'Happens entirely on your device. Keep the app open.',
          progress: _renderProgress,
          icon: Icons.auto_awesome_rounded,
        );
      case _Stage.done:
        return _DoneView(file: _output!, onShare: _share, onCreateAgain: _start);
      case _Stage.error:
        return _Status(
          title: 'Render failed',
          subtitle: _error?.toString() ?? 'Please try again.',
          icon: Icons.error_outline,
          action: FilledButton.tonal(onPressed: _start, child: const Text('Retry')),
        );
    }
  }

  Future<void> _share() async {
    if (_output == null) return;
    await Share.shareXFiles([XFile(_output!.path)], text: _template?.title ?? 'My video');
  }
}

class _Status extends StatelessWidget {
  const _Status({required this.title, required this.icon, this.subtitle, this.progress, this.action});
  final String title;
  final String? subtitle;
  final double? progress;
  final IconData icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 48),
          const SizedBox(height: AppTheme.space16),
          Text(title, style: Theme.of(context).textTheme.titleLarge, textAlign: TextAlign.center),
          if (subtitle != null) ...[
            const SizedBox(height: AppTheme.space4),
            Text(subtitle!, style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
          ],
          if (progress != null) ...[
            const SizedBox(height: AppTheme.space24),
            LinearProgressIndicator(value: progress, minHeight: 6),
            const SizedBox(height: AppTheme.space4),
            Text('${((progress ?? 0) * 100).toStringAsFixed(0)}%'),
          ],
          if (action != null) ...[
            const SizedBox(height: AppTheme.space16),
            action!,
          ],
        ],
      ),
    );
  }
}

class _DoneView extends StatelessWidget {
  const _DoneView({required this.file, required this.onShare, required this.onCreateAgain});
  final File file;
  final VoidCallback onShare;
  final VoidCallback onCreateAgain;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.check_circle_rounded, size: 64, color: Colors.green),
        const SizedBox(height: AppTheme.space12),
        Text('Saved to gallery', style: Theme.of(context).textTheme.titleLarge),
        Text(file.path, style: Theme.of(context).textTheme.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
        const SizedBox(height: AppTheme.space24),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            OutlinedButton.icon(onPressed: onCreateAgain, icon: const Icon(Icons.replay_rounded), label: const Text('Again')),
            const SizedBox(width: AppTheme.space12),
            FilledButton.icon(onPressed: onShare, icon: const Icon(Icons.share_rounded), label: const Text('Share')),
          ],
        ),
      ],
    );
  }
}
