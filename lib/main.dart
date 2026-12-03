import 'package:flutter/material.dart';

void main() => runApp(const DevCorpApp());

class DevCorpApp extends StatelessWidget {
  const DevCorpApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aura Asistent inteligent',
      theme: ThemeData.dark(useMaterial3: true),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Aura Asistent inteligent')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Text('Objetivo: Crea “Aura Asistente Inteligente” para Yovany Moreno, Venezuela (español, UTC-4), como UN SOLO proyecto Flutter Android, UN SOLO repositorio'),
      ),
    );
  }
}
