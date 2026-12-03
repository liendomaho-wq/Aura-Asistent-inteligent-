# Aura Asistent inteligent

> Generado y versionado en el workspace aislado de **DevCorp IA** (`aura-asistent-inteligent-a3tv`).

## Objetivo del Proyecto
Crea “Aura Asistente Inteligente” para Yovany Moreno, Venezuela (español, UTC-4), como UN SOLO proyecto Flutter Android, UN SOLO repositorio y UN SOLO APK final. Tecno POVA 5, Android 14, minSdk 26, targetSdk 34, Dart 3, null safety, sin root. Empieza ahora únicamente con la base y una primera versión funcional de la Fase 1; deja las fases 2–5 para iteraciones posteriores sobre este mismo repositorio.

Usa arquitectura por features, Riverpod, una capa tools compartida con parámetros/resultados tipados y function calling, Dio, Drift/SQLite, shared_preferences y flutter_secure_storage. Mantén el system prompt editable en archivo de configuración. Interfaz navy/negra (#05070F–#0B1226), núcleo neuronal CustomPainter cian/violeta/dorado: respira en reposo, reacciona al micrófono, cambia al pensar y pulsa al hablar. Aura es una mayordoma cálida, serena y breve; trata de “usted” y llama “Yovany”. Voz femenina española natural; Gemini TTS Sulafat/Kore si está disponible, flutter_tts como respaldo y modo susurro nocturno. Implementa de forma real onboarding/configuración, chat textual con el proveedor elegido, hora/fecha, batería, calculadora/conversor y notas locales con búsqueda; cada respuesta muestra una tarjeta y usa voz si está habilitada.

Añade pantalla de Permisos que explique Accesibilidad, notificaciones, superposición, acceso de uso, alarmas exactas, No molestar, WRITE_SETTINGS y administrador del dispositivo; muestra estado y abre el ajuste exacto. Incluye guía visual de Ajustes restringidos (Info de la app → ⋮ → Permitir ajustes restringidos). Sin root; no simules: si Android no permite algo, dilo y ofrece alternativa. Pide confirmación antes de llamadas, SMS, borrar, publicar, pagar o enviar; nunca publiques ni envíes sin aprobación. Ninguna clave/token/contraseña en código, assets, logs o Git; claves IA solo en flutter_secure_storage y avisa qué datos salen a la nube.

Crea estructura mantenible, manejo de errores y estados vacíos, pruebas iniciales, README.md, LIMITACIONES.md, CHANGELOG.md y .gitignore. Añade GitHub Actions para flutter analyze, pruebas y build; diseña la firma release para usar GitHub Secrets en CI, sin subir el keystore ni key.properties. Antes de terminar ejecuta flutter analyze y pruebas disponibles, corrige errores y resume qué funciona, límites reales y siguiente fase. No afirmes que generaste un APK firmado si el workflow no lo compiló.

## Flujo de Trabajo y Seguridad
- Rama principal protegida: `main` (solo se actualiza tras aprobación del CEO).
- Rama activa de trabajo: `feat/inicial`.
- Incluye workflow CI/CD en `.github/workflows/`.

## Compilar APK descargable
Al subir este repositorio a GitHub, el workflow `.github/workflows/build-apk.yml` compila `app-release.apk` y lo publica en **GitHub Releases** para descarga directa en tu teléfono.
