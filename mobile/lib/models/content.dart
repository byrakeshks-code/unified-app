/// Data models for the three content types and the cross-cutting
/// Category + Collection entities. Kept as plain records-free DTOs so they
/// can be serialized to Hive via JSON encoding.
abstract class ContentItem {
  String get kindTag;
  int get id;
  String get title;
  String? get thumbUrl;
}

class VideoTemplateItem implements ContentItem {
  VideoTemplateItem({
    required this.id,
    required this.title,
    required this.slug,
    required this.durationSec,
    required this.photoSlots,
    required this.aspectRatio,
    required this.hasAudio,
    required this.hasText,
    this.description,
    this.thumbnailUrl,
    this.previewVideoUrl,
    this.blurhash,
    this.downloadSizeBytes = 0,
  });

  @override
  final int id;
  @override
  final String title;
  final String slug;
  final String? description;
  final int durationSec;
  final int photoSlots;
  final String aspectRatio;
  final bool hasAudio;
  final bool hasText;
  final String? thumbnailUrl;
  final String? previewVideoUrl;
  final String? blurhash;
  final int downloadSizeBytes;

  @override
  String get kindTag => 'video_template';

  @override
  String? get thumbUrl => thumbnailUrl;

  factory VideoTemplateItem.fromJson(Map<String, dynamic> j) => VideoTemplateItem(
        id: j['id'] as int,
        title: j['title'] as String,
        slug: j['slug'] as String,
        description: j['description'] as String?,
        durationSec: (j['duration_sec'] as num).toInt(),
        photoSlots: (j['photo_slots'] as num).toInt(),
        aspectRatio: (j['aspect_ratio'] as String?) ?? '9:16',
        hasAudio: (j['has_audio'] as bool?) ?? false,
        hasText: (j['has_text'] as bool?) ?? false,
        thumbnailUrl: j['thumbnail_url'] as String?,
        previewVideoUrl: j['preview_video_url'] as String?,
        blurhash: j['blurhash'] as String?,
        downloadSizeBytes: (j['download_size_bytes'] as num?)?.toInt() ?? 0,
      );
}

enum MediaKind { image, video, gif, textCard }

MediaKind _parseKind(String s) => switch (s) {
      'video' => MediaKind.video,
      'gif' => MediaKind.gif,
      'text_card' => MediaKind.textCard,
      _ => MediaKind.image,
    };

class MediaItemEntity implements ContentItem {
  MediaItemEntity({
    required this.id,
    required this.title,
    required this.slug,
    required this.kind,
    this.description,
    this.fileUrl,
    this.thumbUrl,
    this.mediumUrl,
    this.blurhash,
    this.width,
    this.height,
    this.durationSec,
    this.fileSize = 0,
    this.mimeType,
  });

  @override
  final int id;
  @override
  final String title;
  final String slug;
  final String? description;
  final MediaKind kind;
  final String? fileUrl;
  @override
  final String? thumbUrl;
  final String? mediumUrl;
  final String? blurhash;
  final int? width;
  final int? height;
  final double? durationSec;
  final int fileSize;
  final String? mimeType;

  @override
  String get kindTag => 'media_item';

  factory MediaItemEntity.fromJson(Map<String, dynamic> j) => MediaItemEntity(
        id: j['id'] as int,
        title: j['title'] as String,
        slug: j['slug'] as String,
        kind: _parseKind(j['kind'] as String),
        description: j['description'] as String?,
        fileUrl: j['file_url'] as String?,
        thumbUrl: j['thumb_url'] as String?,
        mediumUrl: j['medium_url'] as String?,
        blurhash: j['blurhash'] as String?,
        width: (j['width'] as num?)?.toInt(),
        height: (j['height'] as num?)?.toInt(),
        durationSec: (j['duration_sec'] as num?)?.toDouble(),
        fileSize: (j['file_size'] as num?)?.toInt() ?? 0,
        mimeType: j['mime_type'] as String?,
      );
}

class StickerEntity {
  StickerEntity({required this.id, required this.fileUrl, required this.emojis, this.fileSize = 0});
  final int id;
  final String fileUrl;
  final List<String> emojis;
  final int fileSize;
  factory StickerEntity.fromJson(Map<String, dynamic> j) => StickerEntity(
        id: j['id'] as int,
        fileUrl: (j['file_url'] as String?) ?? '',
        emojis: ((j['emojis'] as List?) ?? const []).map((e) => e.toString()).toList(),
        fileSize: (j['file_size'] as num?)?.toInt() ?? 0,
      );
}

class StickerPackItem implements ContentItem {
  StickerPackItem({
    required this.id,
    required this.identifier,
    required this.name,
    required this.slug,
    required this.publisher,
    required this.isAnimated,
    this.trayIconUrl,
    this.blurhash,
    this.publisherEmail,
    this.publisherWebsite,
    this.privacyPolicyWebsite,
    this.licenseAgreementWebsite,
    this.stickers = const [],
  });

  @override
  final int id;
  final String identifier;
  final String name;
  final String slug;
  final String publisher;
  final bool isAnimated;
  final String? trayIconUrl;
  final String? blurhash;
  final String? publisherEmail;
  final String? publisherWebsite;
  final String? privacyPolicyWebsite;
  final String? licenseAgreementWebsite;
  final List<StickerEntity> stickers;

  @override
  String get kindTag => 'sticker_pack';

  @override
  String get title => name;

  @override
  String? get thumbUrl => trayIconUrl;

  factory StickerPackItem.fromJson(Map<String, dynamic> j) => StickerPackItem(
        id: j['id'] as int,
        identifier: j['identifier'] as String,
        name: j['name'] as String,
        slug: j['slug'] as String,
        publisher: (j['publisher'] as String?) ?? 'Unified Media App',
        isAnimated: (j['is_animated'] as bool?) ?? false,
        trayIconUrl: j['tray_icon_url'] as String?,
        blurhash: j['blurhash'] as String?,
        publisherEmail: j['publisher_email'] as String?,
        publisherWebsite: j['publisher_website'] as String?,
        privacyPolicyWebsite: j['privacy_policy_website'] as String?,
        licenseAgreementWebsite: j['license_agreement_website'] as String?,
        stickers: ((j['stickers'] as List?) ?? const [])
            .map((s) => StickerEntity.fromJson(Map<String, dynamic>.from(s as Map)))
            .toList(),
      );
}

class CategoryEntity {
  CategoryEntity({
    required this.id,
    required this.slug,
    required this.name,
    this.parentId,
    this.icon,
    this.coverImageUrl,
    this.children = const [],
  });

  final int id;
  final int? parentId;
  final String slug;
  final String name;
  final String? icon;
  final String? coverImageUrl;
  final List<CategoryEntity> children;

  factory CategoryEntity.fromJson(Map<String, dynamic> j) => CategoryEntity(
        id: j['id'] as int,
        parentId: (j['parent_id'] as num?)?.toInt(),
        slug: j['slug'] as String,
        name: j['name'] as String,
        icon: j['icon'] as String?,
        coverImageUrl: j['cover_image_url'] as String?,
        children: ((j['children'] as List?) ?? const [])
            .map((c) => CategoryEntity.fromJson(Map<String, dynamic>.from(c as Map)))
            .toList(),
      );
}

class CollectionEntity {
  CollectionEntity({
    required this.id,
    required this.slug,
    required this.name,
    this.description,
    this.coverImageUrl,
    this.isFeatured = false,
  });

  final int id;
  final String slug;
  final String name;
  final String? description;
  final String? coverImageUrl;
  final bool isFeatured;

  factory CollectionEntity.fromJson(Map<String, dynamic> j) => CollectionEntity(
        id: j['id'] as int,
        slug: j['slug'] as String,
        name: j['name'] as String,
        description: j['description'] as String?,
        coverImageUrl: j['cover_image_url'] as String?,
        isFeatured: (j['is_featured'] as bool?) ?? false,
      );
}

class CursorPage<T> {
  CursorPage({required this.items, this.nextCursor});
  final List<T> items;
  final String? nextCursor;
}
