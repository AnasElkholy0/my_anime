import 'package:flutter_test/flutter_test.dart';
import 'package:myanime_1/models/anime.dart';

void main() {
  test('parses null and missing Kitsu fields safely', () {
    final anime = Anime.fromJson({
      'id': '123',
      'attributes': {
        'canonicalTitle': 'Upcoming show',
        'description': '',
        'averageRating': null,
        'posterImage': null,
        'episodeCount': null,
      },
    });

    expect(anime.id, '123');
    expect(anime.name, 'Upcoming show');
    expect(anime.desc, 'No description');
    expect(anime.rating, isNull);
    expect(anime.image, isNull);
    expect(anime.episodeCount, isNull);
  });
}
