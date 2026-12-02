import 'package:go_router/go_router.dart';
import 'pages/favourites_page.dart';
import 'pages/home_page.dart';
import 'pages/login_page.dart';
import 'services/auth_service.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  refreshListenable: AuthService.instance,
  redirect: (context, state) {
    final signedIn = AuthService.instance.currentUsername != null;
    final onLogin = state.matchedLocation == '/login';
    if (!signedIn && !onLogin) return '/login';
    if (signedIn && (onLogin || state.matchedLocation == '/')) return '/home';
    if (state.matchedLocation == '/') return '/login';
    return null;
  },
  routes: [
    GoRoute(path: '/', builder: (context, state) => const LoginPage()),
    GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
    GoRoute(path: '/home', builder: (context, state) => const HomePage()),
    GoRoute(path: '/fav', builder: (context, state) => const FavouritesPage()),
  ],
);
