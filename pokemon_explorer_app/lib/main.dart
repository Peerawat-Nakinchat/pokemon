import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokemon_explorer_app/features/auth/presentation/login_screen.dart';
void main() {
  // 📍 คลุมแอปด้วย ProviderScope เพื่อเปิดใช้งาน Riverpod ทั้งโปรเจกต์
  runApp(const ProviderScope(child: PokemonApp()));
}

class PokemonApp extends StatelessWidget {
  const PokemonApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pokemon Explorer',
      debugShowCheckedModeBanner: false, // เอาป้าย Debug มุมขวาบนออก
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.red), // ธีมสีแดงสไตล์โปเกบอล
        useMaterial3: true,
      ),
      home: const LoginScreen(),
    );
  }
}