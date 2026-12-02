import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../models/anime.dart';
import '../services/anime_service.dart';
import '../core/errors/api_exception.dart';
import '../services/auth_service.dart';
import '../services/favourites_service.dart';
import '../widgets/anime_grid.dart';
import '../widgets/app_drawer.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  final _favouritesService = FavouritesService();
  final List<Anime> _anime = [];
  final Set<String> _activeRequests = {};
  Set<String> _favouriteIds = {};
  Timer? _debounce;
  bool _loading = true;
  bool _loadingMore = false;
  int? _nextOffset = 0;
  int _totalCount = 0;
  int _generation = 0;
  String? _error;
  String? _pageError;
  bool _upcoming = false;

  @override
  void initState() {
    super.initState();
    debugPrint('Home: initState');
    _scrollController.addListener(_onScroll);
    _loadFavourites();
    _loadFirstPage();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  String? get _username => AuthService.instance.currentUsername;

  Future<void> _loadFavourites() async {
    final user = _username;
    if (user == null) return;
    final ids = await _favouritesService.getIds(user);
    if (!mounted || user != _username) return;
    setState(() => _favouriteIds = ids.toSet());
  }

  Future<void> _toggleFavourite(Anime item) async {
    final user = _username;
    if (user == null) return;
    await _favouritesService.toggle(user, item.id);
    if (!mounted) return;
    setState(() {
      if (_favouriteIds.contains(item.id)) {
        _favouriteIds.remove(item.id);
      } else {
        _favouriteIds.add(item.id);
      }
    });
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () => _loadFirstPage());
  }

  Future<void> _loadFirstPage() async {
    final generation = ++_generation;
    setState(() {
      _loading = true;
      _loadingMore = false;
      _error = null;
      _pageError = null;
      _nextOffset = 0;
      _totalCount = 0;
      _anime.clear();
    });
    await _loadPage(0, generation: generation);
  }

  Future<void> _loadPage(int offset, {required int generation}) async {
    final requestKey = '$generation:$offset';
    if (!mounted || generation != _generation || !_activeRequests.add(requestKey)) return;
    setState(() {
      if (offset == 0) {
        _loading = true;
      } else {
        _loadingMore = true;
      }
    });
    try {
      final page = await AnimeService.getPage(offset: offset, search: _searchController.text, upcoming: _upcoming);
      if (!mounted || generation != _generation) return;
      setState(() {
        _anime.addAll(page.anime.where((item) => !_anime.any((existing) => existing.id == item.id)));
        _totalCount = page.count;
        _nextOffset = page.nextOffset;
        _loading = false;
        _loadingMore = false;
        _error = null;
        _pageError = null;
      });
    } on ApiException catch (error) {
      if (!mounted || generation != _generation) return;
      setState(() {
        _loading = false;
        _loadingMore = false;
        if (offset == 0) {
          _error = error.message;
        } else {
          _pageError = error.message;
        }
      });
      if (offset > 0) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message)));
    } catch (_) {
      if (!mounted || generation != _generation) return;
      const message = 'Could not read anime from Kitsu. Please retry.';
      setState(() {
        _loading = false;
        _loadingMore = false;
        if (offset == 0) {
          _error = message;
        } else {
          _pageError = message;
        }
      });
      if (offset > 0) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(message)));
    } finally {
      _activeRequests.remove(requestKey);
    }
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.extentAfter < 500 && !_loadingMore && _nextOffset != null) {
      _loadPage(_nextOffset!, generation: _generation);
    }
  }

  Future<void> _loadMore() async {
    final offset = _nextOffset;
    if (offset != null && !_loadingMore) await _loadPage(offset, generation: _generation);
  }

  Future<void> _openFavourites() async {
    Navigator.of(context).pop();
    await context.push('/fav');
    if (!mounted) return;
    await _loadFavourites();
  }

  Widget _emptyState(IconData icon, String title, {String? subtitle, VoidCallback? retry}) => ListView(physics: const AlwaysScrollableScrollPhysics(), children: [SizedBox(height: MediaQuery.sizeOf(context).height * .22), Icon(icon, size: 54, color: const Color(0xFFB49AFF)), const SizedBox(height: 14), Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)), if (subtitle != null) Padding(padding: const EdgeInsets.all(12), child: Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white54))), if (retry != null) Center(child: TextButton.icon(onPressed: retry, icon: const Icon(Icons.refresh), label: const Text('Retry')))]);

  @override
  Widget build(BuildContext context) {
    final search = _searchController.text.trim();
    return Scaffold(
      appBar: AppBar(title: const Text('Discover anime', style: TextStyle(fontWeight: FontWeight.w800)), actions: [Padding(padding: const EdgeInsets.only(right: 16), child: Center(child: Text('$_totalCount titles', style: const TextStyle(color: Colors.white54, fontSize: 12))))]),
      drawer: AppDrawer(selected: '/home', onOpenFavourites: _openFavourites),
      body: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(18, 8, 18, 4), child: TextField(controller: _searchController, onChanged: _onSearchChanged, textInputAction: TextInputAction.search, decoration: InputDecoration(hintText: 'Search anime…', prefixIcon: const Icon(Icons.search), suffixIcon: search.isEmpty ? null : IconButton(onPressed: () { _searchController.clear(); _onSearchChanged(''); }, icon: const Icon(Icons.close))))),
        Padding(padding: const EdgeInsets.fromLTRB(18, 0, 18, 4), child: Row(children: [
          FilterChip(label: const Text('Upcoming'), selected: _upcoming, onSelected: (selected) { setState(() => _upcoming = selected); _loadFirstPage(); }),
          const SizedBox(width: 8),
          if (_upcoming) const Text('Unrated anime may show N/A', style: TextStyle(color: Colors.white38, fontSize: 11)),
        ])),
        Expanded(child: RefreshIndicator(onRefresh: _loadFirstPage, child: _loading && _anime.isEmpty
            ? ListView(physics: const AlwaysScrollableScrollPhysics(), children: [SizedBox(height: MediaQuery.sizeOf(context).height * .25), const Center(child: CircularProgressIndicator()), const SizedBox(height: 14), const Center(child: Text('Finding your next favorite…'))])
            : _error != null && _anime.isEmpty
                ? _emptyState(Icons.wifi_off_rounded, 'Could not load anime', subtitle: _error, retry: _loadFirstPage)
                : _anime.isEmpty && _totalCount == 0 && !_loading
                    ? _emptyState(Icons.search_off, 'No results for "$search"')
                    : AnimeGrid(controller: _scrollController, anime: _anime, favouriteIds: _favouriteIds, onFavourite: _toggleFavourite, loadingMore: _loadingMore, error: _pageError, onRetry: _loadMore))),
      ]),
    );
  }
}
