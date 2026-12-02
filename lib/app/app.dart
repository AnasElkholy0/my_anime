import 'package:flutter/material.dart';
import '../router.dart';

class MyAnimeApp extends StatelessWidget {
  const MyAnimeApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp.router(
        title: 'MyAnime',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: const Color(0xFF101016),
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFB49AFF), brightness: Brightness.dark, surface: const Color(0xFF1A1A24)),
          useMaterial3: true,
          cardTheme: CardThemeData(color: const Color(0xFF1B1B26), elevation: 2, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
          inputDecorationTheme: InputDecorationTheme(
            filled: true, fillColor: const Color(0xFF20202B),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Color(0xFF32323F))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Color(0xFFB49AFF))),
          ),
        ),
        routerConfig: appRouter,
      );
}
