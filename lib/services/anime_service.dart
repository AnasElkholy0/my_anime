import '../core/errors/api_exception.dart';
import '../models/anime.dart';

import '../core/api/api_client.dart';

class AnimePage {
  const AnimePage({required this.anime, required this.count, required this.nextOffset});
  final List<Anime> anime;
  final int count;
  final int? nextOffset;
}

class AnimeService {
  AnimeService._();
  static const int pageSize = 20;
  static const String _fields = 'id,canonicalTitle,description,averageRating,posterImage,episodeCount';

  static Future<AnimePage> getPage({int offset = 0, String? search, bool upcoming = false}) async {
    final query = <String, dynamic>{
      'page[limit]': pageSize,
      'page[offset]': offset,
      'fields[anime]': _fields,
    };
    if (search != null && search.trim().isNotEmpty) query['filter[text]'] = search.trim();
    if (upcoming) query['filter[status]'] = 'upcoming';
    return _parsePage(await ApiClient.instance.get('/anime', queryParameters: query));
  }

  static Future<List<Anime>> getByIds(List<String> ids) async {
    if (ids.isEmpty) return const [];
    final response = await ApiClient.instance.get('/anime', queryParameters: {
      'filter[id]': ids.join(','),
      'fields[anime]': _fields,
      'page[limit]': pageSize,
    });
    final data = response.data;
    if (data is! Map || data['data'] is! List) throw const ApiException('Kitsu returned an unexpected response. Please retry.');
    return _models(data['data'] as List);
  }

  static AnimePage _parsePage(dynamic response) {
    final data = response.data;
    if (data is! Map || data['data'] is! List) throw const ApiException('Kitsu returned an unexpected response. Please retry.');
    final links = data['links'];
    final count = data['meta'] is Map ? int.tryParse('${data['meta']['count']}') ?? 0 : 0;
    int? nextOffset;
    final next = links is Map ? links['next'] : null;
    if (next is String && next.isNotEmpty) {
      try {
        final query = Uri.parse(next).queryParameters;
        nextOffset = int.tryParse(query['page[offset]'] ?? '');
      } on FormatException {
        nextOffset = null;
      }
    }
    return AnimePage(anime: _models(data['data'] as List), count: count, nextOffset: nextOffset);
  }

  static List<Anime> _models(List items) {
    final result = <Anime>[];
    for (final item in items) {
      try {
        final anime = Anime.fromJson(item);
        if (anime.id.isNotEmpty) result.add(anime);
      } on Object {
        // A malformed resource must not prevent the rest of the page from loading.
      }
    }
    return result;
  }
}
