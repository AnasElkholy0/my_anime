import 'package:flutter/material.dart';
import '../models/anime.dart';
import 'anime_card.dart';

class AnimeGrid extends StatelessWidget {
  const AnimeGrid({super.key, required this.anime, required this.favouriteIds, required this.onFavourite, this.controller, this.onScroll, this.loadingMore = false, this.error, this.onRetry});
  final List<Anime> anime;
  final Set<String> favouriteIds;
  final ValueChanged<Anime> onFavourite;
  final ScrollController? controller;
  final VoidCallback? onScroll;
  final bool loadingMore;
  final String? error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final count = width > 1100 ? 6 : width > 800 ? 5 : width > 600 ? 4 : width > 380 ? 2 : 1;
    return GridView.builder(
      controller: controller,
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
      physics: const AlwaysScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: count, crossAxisSpacing: 14, mainAxisSpacing: 14, childAspectRatio: .60),
      itemCount: anime.length + ((loadingMore || error != null) ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= anime.length) {
          if (error != null) return Center(child: TextButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh), label: const Text('Retry')));
          return const Center(child: SizedBox.square(dimension: 26, child: CircularProgressIndicator(strokeWidth: 2)));
        }
        final item = anime[index];
        return AnimeCard(anime: item, isFavourite: favouriteIds.contains(item.id), onFavourite: () => onFavourite(item));
      },
    );
  }
}
