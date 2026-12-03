# Registro de cambios

## 1.1.0 — 3 de diciembre de 2026

Voz avanzada, comunicación y productividad. Cada función muestra una tarjeta y, si la voz está activa, se lee.

- «Oye Aura» con Vosk en el teléfono y una gramática corta. El modelo español se descarga la primera vez (unos 40 MB) y no va dentro del repositorio. No se usa Porcupine.
- Modo seguimiento por turnos. «Gracias Aura», «eso es todo», «silencio» o «deja de escuchar» lo detienen.
- Servicio en primer plano con notificación visible, botón flotante si se concedió dibujar encima, y botón del auricular mientras la sesión de medios de Aura está activa.
- Guía para dejar a Aura como asistente digital. Si Android no la lista, la pantalla lo dice.
- Respuesta a notificaciones que traen un campo de respuesta, con confirmación. El resumen agrupa el texto visible, no el chat.
- Borradores de Gmail. Aura no envía correo. Hace falta el proyecto de Google Cloud del dueño.
- Filtro de llamadas con las reglas que usted guarda, contactos (ya en 1.0) y registro de llamadas.
- Notas por significado con vectores de Gemini y, si no hay clave o el vector falla, búsqueda por palabras.
- Tareas, Pomodoro de 25 y 5 minutos, hábitos, resumen al pedirlo y aviso diario a las 8 que no incluye la lista de tareas.
- Lectura de PDF con capa de texto, acta a partir de una grabación transcrita, carpeta privada de archivos, control de la música que publique una sesión, grabación con transcripción y compartir hacia y desde Aura.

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
