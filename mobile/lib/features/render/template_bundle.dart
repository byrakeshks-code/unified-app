import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart' show sha256;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/network/api_client.dart';
import 'timeline.dart';

/// Downloads a template bundle (zip), SHA-verifies it, unpacks it, and
/// returns a handle pointing at the extracted timeline + assets.
///
/// Bundles are cached forever under `<cacheDir>/template-bundles/<id>` so
/// repeat renders of the same template are instant.
class TemplateBundle {
  TemplateBundle({required this.dir, required this.timeline});

  final Directory dir;
  final Timeline timeline;

  String assetPath(String rel) => p.join(dir.path, rel);
}

class TemplateBundleDownloader {
  TemplateBundleDownloader(this._api);
  final ApiClient _api;

  Future<TemplateBundle> fetch(int templateId, {void Function(double)? onProgress}) async {
    final base = await getTemporaryDirectory();
    final bundleDir = Directory(p.join(base.path, 'template-bundles', templateId.toString()));
    final timelineFile = File(p.join(bundleDir.path, 'timeline.json'));
    if (timelineFile.existsSync()) {
      return TemplateBundle(
        dir: bundleDir,
        timeline: Timeline.fromJson(jsonDecode(timelineFile.readAsStringSync()) as Map<String, dynamic>),
      );
    }

    final meta = await _api.getJson('/video-templates/$templateId/bundle');
    final url = meta['download_url'] as String;
    final expectedSha = meta['sha256'] as String?;

    final tmp = File(p.join(base.path, 'template-$templateId.zip'));
    if (tmp.existsSync()) tmp.deleteSync();
    await _api.download(url, tmp.path, onReceive: (a, b) => onProgress?.call(b > 0 ? a / b : 0));

    final bytes = await tmp.readAsBytes();
    if (expectedSha != null && expectedSha.isNotEmpty) {
      final actual = sha256.convert(bytes).toString();
      if (actual != expectedSha) {
        tmp.deleteSync();
        throw const FormatException('Bundle SHA256 mismatch');
      }
    }

    _unzip(bytes, bundleDir);
    tmp.deleteSync();

    if (!timelineFile.existsSync()) {
      throw const FormatException('Bundle is missing timeline.json');
    }
    return TemplateBundle(
      dir: bundleDir,
      timeline: Timeline.fromJson(jsonDecode(timelineFile.readAsStringSync()) as Map<String, dynamic>),
    );
  }

  void _unzip(Uint8List bytes, Directory target) {
    if (target.existsSync()) target.deleteSync(recursive: true);
    target.createSync(recursive: true);
    final archive = ZipDecoder().decodeBytes(bytes);
    for (final f in archive) {
      final outPath = p.join(target.path, f.name);
      if (f.isFile) {
        final file = File(outPath);
        file.parent.createSync(recursive: true);
        file.writeAsBytesSync(f.content as List<int>);
      } else {
        Directory(outPath).createSync(recursive: true);
      }
    }
  }
}
