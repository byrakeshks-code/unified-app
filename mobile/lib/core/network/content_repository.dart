import '../../models/content.dart';
import 'api_client.dart';

/// Thin repository that maps the v1 API into typed models.
/// Lives in /core so features can depend on it without cross-feature imports.
class ContentRepository {
  ContentRepository(this._api);
  final ApiClient _api;

  Future<Map<String, dynamic>> home() => _api.getJson('/home');

  Future<List<CategoryEntity>> categories() async {
    final r = await _api.getJson('/categories');
    return ((r['data'] as List?) ?? const [])
        .map((c) => CategoryEntity.fromJson(Map<String, dynamic>.from(c as Map)))
        .toList();
  }

  Future<CursorPage<VideoTemplateItem>> videoTemplates({
    int? category,
    int? collection,
    String? q,
    String? cursor,
    int perPage = 20,
  }) async {
    final r = await _api.getJson('/video-templates', query: {
      if (category != null) 'category': category,
      if (collection != null) 'collection': collection,
      if (q != null && q.isNotEmpty) 'q': q,
      if (cursor != null) 'cursor': cursor,
      'per_page': perPage,
    });
    final items = ((r['data'] as List?) ?? const [])
        .map((e) => VideoTemplateItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    return CursorPage(items: items, nextCursor: (r['meta']?['next_cursor']) as String?);
  }

  Future<CursorPage<MediaItemEntity>> media({
    String? kind,
    int? category,
    int? collection,
    String? q,
    String? cursor,
    int perPage = 24,
  }) async {
    final r = await _api.getJson('/media', query: {
      if (kind != null) 'kind': kind,
      if (category != null) 'category': category,
      if (collection != null) 'collection': collection,
      if (q != null && q.isNotEmpty) 'q': q,
      if (cursor != null) 'cursor': cursor,
      'per_page': perPage,
    });
    final items = ((r['data'] as List?) ?? const [])
        .map((e) => MediaItemEntity.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    return CursorPage(items: items, nextCursor: (r['meta']?['next_cursor']) as String?);
  }

  Future<CursorPage<StickerPackItem>> stickerPacks({
    int? category,
    int? collection,
    String? q,
    String? cursor,
    int perPage = 15,
  }) async {
    final r = await _api.getJson('/sticker-packs', query: {
      if (category != null) 'category': category,
      if (collection != null) 'collection': collection,
      if (q != null && q.isNotEmpty) 'q': q,
      if (cursor != null) 'cursor': cursor,
      'per_page': perPage,
    });
    final items = ((r['data'] as List?) ?? const [])
        .map((e) => StickerPackItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    return CursorPage(items: items, nextCursor: (r['meta']?['next_cursor']) as String?);
  }

  Future<StickerPackItem> stickerPack(String identifier) async {
    final r = await _api.getJson('/sticker-packs/$identifier');
    return StickerPackItem.fromJson(Map<String, dynamic>.from(r['data'] as Map));
  }

  /// Returns the 3-section payload for a search/category/subcategory screen.
  Future<({List<VideoTemplateItem> templates, List<StickerPackItem> packs, List<MediaItemEntity> media})>
      search({String? q, int? category, int limit = 5}) async {
    final r = await _api.getJson('/search', query: {
      if (q != null && q.isNotEmpty) 'q': q,
      if (category != null) 'category': category,
      'limit': limit,
    });
    return (
      templates: ((r['video_templates'] as List?) ?? const [])
          .map((e) => VideoTemplateItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      packs: ((r['sticker_packs'] as List?) ?? const [])
          .map((e) => StickerPackItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      media: ((r['media'] as List?) ?? const [])
          .map((e) => MediaItemEntity.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
    );
  }

  Future<Map<String, dynamic>> collection(String slug) => _api.getJson('/collections/$slug');

  Future<Map<String, dynamic>> templateBundleUrl(int id) => _api.getJson('/video-templates/$id/bundle');

  Future<Map<String, dynamic>> mediaDownloadUrl(int id) => _api.postJson('/media/$id/download');

  Future<void> postEvent(String name, {String? subjectType, int? subjectId, Map<String, dynamic>? payload}) =>
      _api.postJson('/events', body: {
        'name': name,
        if (subjectType != null) 'subject_type': subjectType,
        if (subjectId != null) 'subject_id': subjectId,
        if (payload != null) 'payload': payload,
      });

  Future<void> updatePreferences(Map<String, dynamic> prefs) =>
      _api.putJson('/devices/preferences', body: {'preferences': prefs});

  Future<void> stickerPackAdded(String identifier) =>
      _api.postJson('/sticker-packs/$identifier/added');
}
