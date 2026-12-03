# Registro de cambios

## 1.0.0 — 3 de diciembre de 2026

Primera versión usable de Aura Asistente Inteligente, pensada para un Tecno POVA 5 con Android 14.

- Conversación por voz y por texto. Cada respuesta se muestra en una tarjeta y, si la voz está activa, se lee.
- Núcleo de partículas que respira en reposo, se agita al oír, cambia al pensar y pulsa al hablar.
- Hora, batería, salud del teléfono, clima (Open-Meteo), notas, recordatorios, calendario, control del teléfono, llamadas y SMS con confirmación, traducción en el dispositivo, lectura de texto y QR, calculadora, conversor, búsqueda con fuente, dólar de Venezuela, gastos, diagnóstico de red y notificaciones activas.
- Gemini como motor principal, OpenRouter solo con modelos `:free` de precio cero si Gemini responde 429, 408, 5xx o se agota el tiempo, y Ollama si se activa el modo offline.
- Las órdenes simples se resuelven en el teléfono y no salen de él.
- Memoria de la conversación cifrada en el teléfono. Las claves de API se guardan en el almacén seguro de Android.
- Pantalla de permisos especiales con la guía de ajustes restringidos.
- Sin keystore, el APK release se firma con la clave de depuración para que la compilación no falle.
