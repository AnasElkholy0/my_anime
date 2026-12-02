import 'package:flutter/material.dart';
import '../models/anime.dart';

class AnimeCard extends StatelessWidget {
  const AnimeCard({super.key, required this.anime, required this.isFavourite, required this.onFavourite});
  final Anime anime;
  final bool isFavourite;
  final VoidCallback onFavourite;

  @override
  Widget build(BuildContext context) => Card(clipBehavior: Clip.antiAlias, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    Expanded(child: Stack(fit: StackFit.expand, children: [
      if (anime.image != null) Image.network(anime.image!, fit: BoxFit.cover, errorBuilder: (_, _, _) => const _PosterPlaceholder()) else const _PosterPlaceholder(),
      Positioned(right: 8, top: 8, child: IconButton.filledTonal(onPressed: onFavourite, tooltip: isFavourite ? 'Remove from favourites' : 'Add to favourites', icon: Icon(isFavourite ? Icons.favorite : Icons.favorite_border, color: isFavourite ? const Color(0xFFFF6B91) : Colors.white))),
      Positioned(left: 8, top: 10, child: Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5), decoration: BoxDecoration(color: Colors.black.withValues(alpha: .72), borderRadius: BorderRadius.circular(10)), child: Text(anime.rating == null ? 'N/A' : '★ ${anime.rating}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)))),
    ])),
    Padding(padding: const EdgeInsets.fromLTRB(11, 10, 11, 12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(anime.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, height: 1.2)),
      const SizedBox(height: 4),
      Text(anime.desc, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white54, fontSize: 11, height: 1.25)),
    ])),
  ]));
}

class _PosterPlaceholder extends StatelessWidget {
  const _PosterPlaceholder();
  @override
  Widget build(BuildContext context) => Container(color: const Color(0xFF282834), child: const Center(child: Icon(Icons.movie_outlined, size: 48, color: Colors.white30)));
}
