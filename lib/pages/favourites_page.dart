import 'package:flutter/material.dart';
import '../models/anime.dart';
import '../services/anime_service.dart';
import '../core/errors/api_exception.dart';
import '../services/auth_service.dart';
import '../services/favourites_service.dart';
import '../widgets/anime_grid.dart';
import '../widgets/app_drawer.dart';

class FavouritesPage extends StatefulWidget {
  const FavouritesPage({super.key});
  @override
  State<FavouritesPage> createState() => _FavouritesPageState();
}

class _FavouritesPageState extends State<FavouritesPage> {
  final _service = FavouritesService();
  List<Anime> _anime = [];
  Set<String> _ids = {};
  bool _loading = true;
  String? _error;
  String? get _username => AuthService.instance.currentUsername;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final user = _username;
    if (user == null) return;
    setState(() { _loading = true; _error = null; });
    try {
      final ids = await _service.getIds(user);
      if (!mounted || user != _username) return;
      if (ids.isEmpty) {
        setState(() { _ids = {}; _anime = []; _loading = false; });
        return;
      }
      final anime = await AnimeService.getByIds(ids);
      if (!mounted || user != _username) return;
      setState(() { _ids = ids.toSet(); _anime = anime; _loading = false; });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() { _error = error.message; _loading = false; });
    }
  }

  Future<void> _remove(Anime anime) async {
    final user = _username;
    if (user == null) return;
    setState(() { _ids.remove(anime.id); _anime.removeWhere((item) => item.id == anime.id); });
    await _service.toggle(user, anime.id);
  }

  void _keepHere() => Navigator.of(context).pop();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Your favourites', style: TextStyle(fontWeight: FontWeight.w800)), actions: [IconButton(onPressed: _load, tooltip: 'Refresh', icon: const Icon(Icons.refresh))]),
    drawer: AppDrawer(selected: '/fav', onOpenFavourites: _keepHere),
    body: _loading
        ? const Center(child: CircularProgressIndicator())
        : _error != null
            ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.cloud_off, color: Color(0xFFB49AFF), size: 48), const SizedBox(height: 14), Text(_error!, textAlign: TextAlign.center), const SizedBox(height: 8), FilledButton.icon(onPressed: _load, icon: const Icon(Icons.refresh), label: const Text('Retry'))])))
            : _anime.isEmpty
                ? const Center(child: Padding(padding: EdgeInsets.all(28), child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.favorite_border, size: 58, color: Color(0xFFB49AFF)), SizedBox(height: 16), Text('No favourites yet', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18))])))
                : RefreshIndicator(onRefresh: _load, child: AnimeGrid(anime: _anime, favouriteIds: _ids, onFavourite: _remove)),
  );
}
