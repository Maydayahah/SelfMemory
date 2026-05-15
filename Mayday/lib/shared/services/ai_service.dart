import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_constants.dart';
import '../models/post.dart';
import '../models/route_plan.dart';
import 'post_repository.dart';
import 'route_repository.dart';

part 'ai_service.g.dart';

@riverpod
AiService aiService(AiServiceRef ref) {
  return AiService(
    ref.watch(postRepositoryProvider),
    ref.watch(routeRepositoryProvider),
  );
}

class AiService {
  AiService(this._postRepo, this._routeRepo);

  final PostRepository _postRepo;
  final RouteRepository _routeRepo;
  final _uuid = const Uuid();

  static const _baseUrl = AppConstants.apiBaseUrl;

  // ── Public API ──────────────────────────────────────────────────────────────

  Future<Post> extractPostFromUrl(String url) async {
    final resp = await http.post(
      Uri.parse('$_baseUrl/import/url'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'url': url}),
    );
    _checkStatus(resp);
    final data = jsonDecode(resp.body) as Map<String, dynamic>;
    return _backendPostToLocal(data, url);
  }

  Future<Post> extractPostFromImage(Uint8List imageBytes) async {
    final req = http.MultipartRequest(
      'POST',
      Uri.parse('$_baseUrl/import/image'),
    )..files.add(http.MultipartFile.fromBytes(
        'image',
        imageBytes,
        filename: 'screenshot.jpg',
      ));
    final streamed = await req.send();
    final resp = await http.Response.fromStream(streamed);
    _checkStatus(resp);
    final data = jsonDecode(resp.body) as Map<String, dynamic>;
    return _backendPostToLocal(data, '');
  }

  Future<RoutePlan> generateRoute() async {
    final posts = await _postRepo.getPosts();
    final withLocation = posts.where((p) => p.hasLocation).toList();

    final resp = await http.post(
      Uri.parse('$_baseUrl/routes/generate'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'posts': withLocation.map(_localPostToSummary).toList(),
      }),
    );
    _checkStatus(resp);
    final data = jsonDecode(resp.body) as Map<String, dynamic>;

    final plan = _backendRouteToLocal(data);
    await _routeRepo.save(plan);
    return plan;
  }

  // ── Mapping: backend (snake_case) → local Flutter model ─────────────────────

  Post _backendPostToLocal(Map<String, dynamic> d, String sourceUrl) {
    final loc = d['location'] as Map<String, dynamic>?;
    return Post(
      uuid: _uuid.v4(),
      title: (d['title'] as String?) ?? '',
      description: (d['description'] as String?) ?? '',
      sourceUrl: (d['source_url'] as String?) ?? sourceUrl,
      sourcePlatform: (d['source_platform'] as String?) ?? 'manual',
      imageUrls: _stringList(d['image_urls']),
      locationName: loc?['name'] as String?,
      address: loc?['address'] as String?,
      latitude: (loc?['latitude'] as num?)?.toDouble(),
      longitude: (loc?['longitude'] as num?)?.toDouble(),
      category: (d['category'] as String?) ?? 'lifestyle',
      tags: _stringList(d['tags']),
      aiSummary: (d['ai_summary'] as String?) ?? '',
      savedAt: DateTime.now(),
    );
  }

  RoutePlan _backendRouteToLocal(Map<String, dynamic> d) {
    final rawStops = d['stops'] as List<dynamic>? ?? [];
    final stops = rawStops.map((s) {
      final m = s as Map<String, dynamic>;
      return RoutePlanStop(
        postUuid: (m['post_uuid'] as String?) ?? '',
        locationName: (m['location_name'] as String?) ?? '',
        latitude: (m['latitude'] as num).toDouble(),
        longitude: (m['longitude'] as num).toDouble(),
        order: (m['order'] as int?) ?? 0,
        note: (m['note'] as String?) ?? '',
        estimatedDuration: m['estimated_duration'] as String?,
      );
    }).toList();

    return RoutePlan(
      uuid: _uuid.v4(),
      title: (d['title'] as String?) ?? '打卡路线',
      description: (d['description'] as String?) ?? '',
      aiSuggestion: (d['ai_suggestion'] as String?) ?? '',
      stops: stops,
      plannedDate: DateTime.now(),
      createdAt: DateTime.now(),
    );
  }

  // ── Mapping: local Flutter model → backend request body ──────────────────────

  Map<String, dynamic> _localPostToSummary(Post p) => {
        'uuid': p.uuid,
        'title': p.title,
        'location_name': p.locationName ?? '',
        'latitude': p.latitude,
        'longitude': p.longitude,
        'category': p.category,
        'tags': p.tags,
        'ai_summary': p.aiSummary ?? '',
      };

  // ── Helpers ───────────────────────────────────────────────────────────────────

  List<String> _stringList(dynamic value) {
    if (value == null) return [];
    return (value as List<dynamic>).cast<String>();
  }

  void _checkStatus(http.Response resp) {
    if (resp.statusCode >= 400) {
      final body = utf8.decode(resp.bodyBytes);
      throw Exception('${resp.statusCode}: $body');
    }
  }
}
