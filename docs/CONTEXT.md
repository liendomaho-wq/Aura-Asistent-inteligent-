# CONTEXT.md — Memoria Técnica (Aura Asistent inteligent)
- Stack: Flutter / Android APK
- Rama: feat/mejora-lic9
- Objetivo: Continúa Aura en el mismo proyecto/repositorio. Completa la Fase 1 con tarjetas generativas validadas mediante JSON tipado (fallback a tarjeta de texto segura), memoria local cifrada/protegida y chat con fallback ante 429/5xx/timeout. Implementa selección de motores: OpenCode como principal cuando esté configurado, Gemini como respaldo, OpenRouter solo modelos con precio cero consultados desde /ap
- Archivos (16): .github/workflows/build-apk.yml, .gitignore, android/app/src/main/AndroidManifest.xml, CHANGELOG.md, docs/ACTA_CIERRE.md, docs/CONTEXT.md, docs/PLAN_ARQUITECTURA.md, docs/PLAN_TECNICO.md, docs/RECEPCION_ALCANCE.md, docs/SECURITY_REPORT.md, lib/core/models/device_diagnostic.dart, lib/main.dart, LIMITATIONS.md, pubspec.yaml, README.md, test/widget_test.dart
- Seguridad: 100/100 · Hallazgos abiertos: 0
