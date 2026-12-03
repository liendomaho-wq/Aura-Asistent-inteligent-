# Aura Asistente Inteligente

> Diseñado e implementado por el equipo de ingeniería de **DevCorp IA** para Yovany Moreno (Venezuela, UTC-4).

## Características Principales (Fase 1)
- **Diagnóstico del Dispositivo**: Medición y cálculo de salud general del dispositivo (0-100) basado exclusivamente en métricas reales disponibles (Batería, Memoria, Almacenamiento, Parches de Seguridad de Android).
- **Clima con Open-Meteo**: Consulta de clima en tiempo real utilizando ubicación actual bajo demanda o consulta de ciudades manual sin exigir permisos obligatorios al inicio.
- **Centro de Controles del Sistema**: Modificación segura de volumen, linterna, apertura de paneles del sistema y control de brillo con verificación de `WRITE_SETTINGS`.
- **Gestión Transparente de Permisos**: Pantalla descriptiva para la gestión de permisos especiales (Accesibilidad, Notificaciones, Superposición, Acceso de uso, Alarmas exactas, No molestar, WRITE_SETTINGS y Administrador de dispositivo) incluyendo la guía visual para desbloquear Ajustes Restringidos en Android 13/14.

## Arquitectura
- **Flutter / Dart**: Patrón modular por features con Riverpod.
- **Seguridad Android 14**: Cumplimiento de especificaciones `foregroundServiceType` y solicitudes contextuales de permisos.

## Compilar y Probar
```bash
flutter pub get
flutter test
flutter build apk --release
```
