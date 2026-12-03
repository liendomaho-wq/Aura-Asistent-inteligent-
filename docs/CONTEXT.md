# CONTEXT.md — Memoria Técnica (Aura Asistent inteligent)
- Stack: Flutter / Android APK
- Rama: feat/mejora-gldz
- Objetivo: Corrige de raíz todos estos hallazgos reales de QA, SAST, Red Team DAST y Hardening sin romper funcionalidad:
- [Hardening/MEDIO] android/app/src/main/AndroidManifest.xml: Falta android:allowBackup="false" (Deshabilita backups ADB sin cifrar añadiendo android:allowBackup="false".)
- Archivos (16): .github/workflows/build-apk.yml, .gitignore, android/app/src/main/AndroidManifest.xml, CHANGELOG.md, docs/ACTA_CIERRE.md, docs/CONTEXT.md, docs/PLAN_ARQUITECTURA.md, docs/PLAN_TECNICO.md, docs/RECEPCION_ALCANCE.md, docs/SECURITY_REPORT.md, lib/core/models/device_diagnostic.dart, lib/main.dart, LIMITATIONS.md, pubspec.yaml, README.md, test/widget_test.dart
- Seguridad: 100/100 · Hallazgos abiertos: 0
