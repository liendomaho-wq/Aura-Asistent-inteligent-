# Plan Técnico (gemini / AI Studio (gemini-3.5-flash-lite))

[
  {
    "path": "docs/PLAN_ARQUITECTURA.md",
    "content": "# Plan de Arquitectura - Aura Asistente Inteligente\\n\\n## Arquitectura por Features\\n- `lib/features/chat`: Interfaz neuronal y chat con proveedores de IA.\\n- `lib/features/permissions`: Gestión de permisos avanzados y guías de ajustes restringidos.\\n- `lib/features/tools`: Herramientas nativas (batería, hora, calculadora, notas).\\n- `lib/features/onboarding`: Configuración inicial y almacenamiento seguro.\\n\\n## Tecnologías\\n- Riverpod para gestión de estado.\\n- flutter_secure_storage para secretos.\\n- Drift/SQLite para persistencia local.\\n"
  },
  {
    "path": "LIMITATIONS.md",
    "content": "# Limitaciones Reales\\n\\n- Sin root: ciertas acciones de sistema profundo requieren la guía manual de Ajustes Restringidos.\\n- Acciones críticas (llamadas, SMS, pagos) requieren siempre confirmación explícita de Yovany.\\n"
  },
  {
    "path": "CHANGELOG.md",
    "content": "# Changelog\\n\\n## 1.0.0\\n- Versión inicial Fase 1: Núcleo neuronal, chat, permisos, herramientas base y almacenamiento seguro.\\n"
  },
  {
    "path": "lib/main.dart",
    "content": "import 'package:flutter/material.dart';\\nimport 'package:flutter_riverpod/flutter_riverpod.dart';\\n\\nvoid main() {\\n  runApp(const ProviderScope(child: DevCorpApp()));\\n}\\n\\nclass DevCorpApp extends StatelessWidget {\\n  const DevCorpApp({super.key});\\n\\n  @override\\n\\n  Widget build(BuildContext context) {\\n    return MaterialApp(\\n      title: 'Aura Asistent inteligent',\\n      theme: ThemeData(\\n        brightness: Brightness.dark,\\n        scaffoldBackgroundColor: const Color(0xFF05070F),\\n        colorScheme: const ColorScheme.dark(\\n          primary: Color(0xFF00E5FF),\\n          secondary: Color(0xFF7C4DFF),\\n          surface: Color(0xFF0B1226),\\n        ),\\n        useMaterial3: true,\\n      ),\\n      home: const HomeScreen(),\\n    );\\n  }\\n}\\n\\nclass HomeScreen extends StatelessWidget {\\n  const HomeScreen({super.key});\\n\\n  @override\\n  Widget build(BuildContext context) {\\n    return Scaffold(\\n      appBar: AppBar(\\n        title: const Text('Aura Asistente Inteligente'),\\n        backgroundColor: const Color(0xFF0B1226),\\n      ),\\n      body: const Center(\\n        child: Padding(\\n          padding: EdgeInsets.all(16),\\n          child: Text(\\n            'Bienvenido, Don Yovany. Aura está inicializada y lista.',\\n            textAlign: TextAlign.center,\\n            style: TextStyle(fontSize: 18, color: Colors.white70),\\n          ),\\n        ),\\n      ),\\n    );\\n  }\\n}\\n"
  },
  {
    "path": "test/widget_test.dart",
    "content": "import 'package:flutter_test/flutter_test.dart';\\nimport 'package:flutter_riverpod/flutter_riverpod.dart';\\nimport 'package:aura_asistent_inteligent_a3tv/main.dart';\\n\\nvoid main() {\\n  testWidgets('Renderiza pantalla inicial correctamente', (tester) async {\\n    await tester.pumpWidget(const ProviderScope(child: DevCorpApp()));\\n    expect(find.text('Aura Asistente Inteligente'), findsOneWidget);\\n  });\\n}\\n"
  }
]
