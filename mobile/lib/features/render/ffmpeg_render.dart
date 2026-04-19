import 'dart:async';
import 'dart:io';

import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit_config.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'template_bundle.dart';
import 'timeline.dart';

/// Turns a [TemplateBundle] + the user's cropped photos into an exported
/// MP4 on disk. Handles optional audio / text / font gracefully — each
/// branch of the ffmpeg command is built conditionally.
///
/// Low-end guardrails: caller can pass [maxWidth] / [maxHeight] to cap
/// output resolution (e.g. 720x1280 on devices with <4 GB RAM).
class FfmpegRenderer {
  FfmpegRenderer();

  Future<File> render({
    required TemplateBundle bundle,
    required List<File> photos,
    void Function(double)? onProgress,
    int? maxWidth,
    int? maxHeight,
  }) async {
    final tl = bundle.timeline;
    if (photos.length != tl.photoSlots.length) {
      throw ArgumentError('Need ${tl.photoSlots.length} photos, got ${photos.length}');
    }

    final outDir = await getTemporaryDirectory();
    final outputFile = File(p.join(outDir.path, 'render-${DateTime.now().millisecondsSinceEpoch}.mp4'));

    final out = tl.output;
    int w = out.width, h = out.height;
    if (maxWidth != null && w > maxWidth) {
      final scale = maxWidth / w;
      w = maxWidth;
      h = (h * scale).round();
    }
    if (maxHeight != null && h > maxHeight) {
      final scale = maxHeight / h;
      h = maxHeight;
      w = (w * scale).round();
    }
    if (w % 2 != 0) w--;
    if (h % 2 != 0) h--;

    final cmd = _buildCommand(
      tl: tl,
      photos: photos,
      bundleDir: bundle.dir.path,
      outputPath: outputFile.path,
      width: w,
      height: h,
    );

    final completer = Completer<File>();

    FFmpegKitConfig.enableStatisticsCallback((stats) {
      final time = stats.getTime();
      if (time > 0 && tl.output.duration > 0) {
        onProgress?.call((time / 1000) / tl.output.duration);
      }
    });

    await FFmpegKit.executeAsync(
      cmd,
      (session) async {
        final rc = await session.getReturnCode();
        if (ReturnCode.isSuccess(rc)) {
          completer.complete(outputFile);
        } else {
          final logs = await session.getAllLogsAsString();
          completer.completeError(Exception('FFmpeg failed: $logs'));
        }
      },
    );

    return completer.future;
  }

  String _buildCommand({
    required Timeline tl,
    required List<File> photos,
    required String bundleDir,
    required String outputPath,
    required int width,
    required int height,
  }) {
    // Build a safe fallback ffmpeg command using photo crossfade + optional audio.
    //
    // If the bundle ships a `filter_complex` string we use it directly after
    // token substitution. Otherwise we synthesize a sensible slideshow.
    final hasCustomFilter = tl.ffmpegSegments.filterComplex.isNotEmpty;

    final inputs = <String>[];
    for (int i = 0; i < photos.length; i++) {
      inputs.add('-loop 1 -t ${(tl.photoSlots[i].end - tl.photoSlots[i].start).toStringAsFixed(2)} -i "${photos[i].path}"');
    }
    String audioArg = '';
    int audioIdx = photos.length;
    if (tl.audio != null) {
      final audioPath = p.join(bundleDir, tl.audio!.file);
      audioArg = '-i "$audioPath"';
    }

    final String filter;
    final String map;
    if (hasCustomFilter) {
      final substituted = _substitutePlaceholders(tl.ffmpegSegments.filterComplex, photos, bundleDir);
      filter = substituted;
      map = tl.ffmpegSegments.maps.map((m) => '-map "$m"').join(' ');
    } else {
      final pieces = <String>[];
      for (int i = 0; i < photos.length; i++) {
        pieces.add('[$i:v]scale=$width:$height:force_original_aspect_ratio=decrease,pad=$width:$height:(ow-iw)/2:(oh-ih)/2,setsar=1[p$i]');
      }
      final concat = List.generate(photos.length, (i) => '[p$i]').join('');
      pieces.add('$concat concat=n=${photos.length}:v=1:a=0,format=yuv420p[v]');
      filter = pieces.join(';');
      map = tl.audio != null ? '-map "[v]" -map $audioIdx:a' : '-map "[v]"';
    }

    final parts = <String>[
      '-y',
      ...inputs,
      if (tl.audio != null) audioArg,
      '-filter_complex "$filter"',
      map,
      '-r ${tl.output.fps}',
      '-c:v libx264 -preset medium -crf 23',
      if (tl.audio != null) '-c:a aac -b:a 128k',
      '-shortest',
      '"$outputPath"',
    ];
    return parts.join(' ');
  }

  String _substitutePlaceholders(String filter, List<File> photos, String bundleDir) {
    var s = filter;
    for (int i = 0; i < photos.length; i++) {
      s = s.replaceAll('{p${i + 1}}', photos[i].path);
      s = s.replaceAll('{pX}', photos[i].path);
    }
    return s;
  }
}
