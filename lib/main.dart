import 'package:flutter/material.dart';
import 'pages/login_page.dart';

void main() {
  runApp(const SiparuApp());
}

class SiparuApp extends StatelessWidget {
  const SiparuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SIPARU - SMAN 1 Lembang',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1D4ED8)),
        useMaterial3: true,
      ),
      home: const LoginPage(),
    );
  }
}
