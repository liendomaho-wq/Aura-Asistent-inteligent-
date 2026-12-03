# Reporte Integral QA + Seguridad (4 Capas) — Aura Asistent inteligent

- **Puntaje Zero-Trust**: **92/100**
- **Pruebas QA ejecutadas**: 4 (XMLCheck(android/app/src/main/AndroidManifest.xml), SyntaxCheck(lib/core/models/device_diagnostic.dart), SyntaxCheck(lib/main.dart), SyntaxCheck(test/widget_test.dart))
- **Sondas Red Team DAST ejecutadas**: 1
- **Hallazgos SAST (Hugo)**: 0
- **Hallazgos DAST (Kira)**: 0
- **Hallazgos Hardening/CI (Gabriel/Valeria)**: 1

## Hallazgos Registrados (1)
- **[Hardening · MEDIO]** `android/app/src/main/AndroidManifest.xml` — Falta android:allowBackup="false": Deshabilita backups ADB sin cifrar añadiendo android:allowBackup="false".
