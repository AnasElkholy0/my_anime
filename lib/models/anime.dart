class Anime {
  const Anime({required this.id, required this.name, required this.desc, required this.image, required this.rating, this.episodeCount});

  final String id;
  final String name;
  final String desc;
  final String? image;
  final String? rating;
  final num? episodeCount;

  factory Anime.fromJson(dynamic raw) {
    final data = raw is Map ? raw : const <dynamic, dynamic>{};
    final attributes = data['attributes'] is Map ? data['attributes'] as Map : const <dynamic, dynamic>{};
    final poster = attributes['posterImage'] is Map ? attributes['posterImage'] as Map : const <dynamic, dynamic>{};
    final id = data['id']?.toString() ?? '';
    final title = attributes['canonicalTitle']?.toString().trim();
    final description = attributes['description']?.toString().trim();
    final image = poster['medium']?.toString();
    final rawRating = attributes['averageRating'];
    final rating = rawRating == null || rawRating.toString().trim().isEmpty ? null : rawRating.toString();
    final rawEpisodes = attributes['episodeCount'];
    final episodes = rawEpisodes is num ? rawEpisodes : num.tryParse(rawEpisodes?.toString() ?? '');

    return Anime(
      id: id,
      name: title == null || title.isEmpty ? 'Unknown title' : title,
      desc: description == null || description.isEmpty ? 'No description' : description,
      image: image == null || image.isEmpty ? null : image,
      rating: rating,
      episodeCount: episodes,
    );
  }
}
