import 'dart:io';

import 'package:dio/dio.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:whatsapp_stickers_handler/model/sticker_pack.dart';
import 'package:whatsapp_stickers_handler/whatsapp_stickers_handler.dart';

import '../../models/content.dart';

/// Downloads a pack's tray icon + stickers to local storage, validates them
/// against WhatsApp's rules, and hands the pack to `whatsapp_stickers_handler`.
///
/// WhatsApp rules enforced here as a defensive guardrail (backend already
/// enforces them in `ProcessStickerPack`):
///   - 3–30 stickers per pack
///   - Static sticker ≤ 100 KB, animated sticker ≤ 500 KB
///   - Tray icon ≤ 50 KB
class WhatsappStickerService {
  WhatsappStickerService._();
  static final WhatsappStickerService instance = WhatsappStickerService._();

  static const _maxStaticStickerBytes = 100 * 1024;
  static const _maxAnimatedStickerBytes = 500 * 1024;
  static const _maxTrayBytes = 50 * 1024;
  static const _minStickers = 3;
  static const _maxStickers = 30;

  final _handler = WhatsappStickersHandler();
  final _dio = Dio();

  Future<bool> isWhatsappInstalled() async {
    try {
      return await _handler.isWhatsAppInstalled;
    } catch (_) {
      return false;
    }
  }

  Future<void> addPack(StickerPackItem pack) async {
    if (pack.stickers.length < _minStickers || pack.stickers.length > _maxStickers) {
      throw StickerValidationException(
        'Packs must have $_minStickers–$_maxStickers stickers (this one has ${pack.stickers.length}).',
      );
    }
    if (pack.trayIconUrl == null || pack.trayIconUrl!.isEmpty) {
      throw const StickerValidationException('Missing tray icon.');
    }

    final dir = await getApplicationSupportDirectory();
    final packDir = Directory(p.join(dir.path, 'sticker-packs', pack.identifier));
    if (!packDir.existsSync()) packDir.createSync(recursive: true);

    final trayLocal = p.join(packDir.path, 'tray.png');
    await _ensureDownloaded(pack.trayIconUrl!, trayLocal);
    _assertSize(trayLocal, _maxTrayBytes, 'Tray icon');

    final stickerPaths = <String>[];
    final maxStickerBytes = pack.isAnimated ? _maxAnimatedStickerBytes : _maxStaticStickerBytes;

    for (final s in pack.stickers) {
      final name = 'sticker-${s.id}.webp';
      final local = p.join(packDir.path, name);
      await _ensureDownloaded(s.fileUrl, local);
      _assertSize(local, maxStickerBytes, 'Sticker ${s.id}');
      stickerPaths.add(local);
    }

    final stickerPack = StickerPack(
      identifier: pack.identifier,
      name: pack.name,
      publisher: pack.publisher,
      trayImage: trayLocal,
      stickers: stickerPaths,
      animatedStickerPack: pack.isAnimated,
      publisherEmail: pack.publisherEmail,
      publisherWebsite: pack.publisherWebsite,
      privacyPolicyWebsite: pack.privacyPolicyWebsite,
      licenseAgreementWebsite: pack.licenseAgreementWebsite,
    );

    await _handler.addStickerPack(stickerPack);
  }

  Future<void> _ensureDownloaded(String url, String savePath) async {
    final file = File(savePath);
    if (file.existsSync() && file.lengthSync() > 0) return;
    try {
      await _dio.download(url, savePath);
    } catch (e) {
      if (file.existsSync()) file.deleteSync();
      throw StickerValidationException('Failed to download asset: $e');
    }
  }

  void _assertSize(String path, int max, String label) {
    final size = File(path).lengthSync();
    if (size > max) {
      throw StickerValidationException('$label is ${(size / 1024).round()} KB, over the ${(max / 1024).round()} KB limit.');
    }
  }
}

class StickerValidationException implements Exception {
  const StickerValidationException(this.message);
  final String message;
  @override
  String toString() => message;
}
