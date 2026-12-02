import 'package:shared_preferences/shared_preferences.dart';

class FavouritesService {
  String _key(String username) => 'myanime.favourites.$username';

  Future<List<String>> getIds(String username) async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getStringList(_key(username)) ?? const [];
  }

  Future<void> toggle(String username, String animeId) async {
    final preferences = await SharedPreferences.getInstance();
    final ids = preferences.getStringList(_key(username)) ?? <String>[];
    if (ids.contains(animeId)) {
      ids.remove(animeId);
    } else {
      ids.add(animeId);
    }
    await preferences.setStringList(_key(username), ids);
  }
}
