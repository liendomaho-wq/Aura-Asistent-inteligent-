# Recepción y Revisión Inicial — Aura Asistent inteligent
- **Responsables**: Sofía Vance (RECEP.PM), Clara Gómez (REVISIÓN)
- **Tipo**: App Android (Flutter / APK)
- **Stack detectado**: Flutter / Android APK (16 archivos base)
- **Objetivo**: Corrige de raíz todos estos hallazgos reales de QA, SAST, Red Team DAST y Hardening sin romper funcionalidad:
- [Hardening/MEDIO] android/app/src/main/AndroidManifest.xml: Falta android:allowBackup="false" (Deshabilita backups ADB sin cifrar añadiendo android:allowBackup="false".)
