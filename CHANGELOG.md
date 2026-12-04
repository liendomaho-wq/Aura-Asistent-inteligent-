# Registro de cambios

## 1.5.0 — 4 de diciembre de 2026

Lo que Android permite de las funciones que faltaban. No es el cierre del catálogo.

- SMS recientes y lectura al llegar, solo con permiso y con el interruptor. No se guardan.
- Colgar pide a Android y dice si lo rechaza. Crear contacto, mailto y WhatsApp abren la otra app o guardan el contacto; no envían solos.
- Gmail puede listar asuntos no leídos si el proyecto tiene `gmail.readonly`. No los marca como leídos ni envía.
- PDF de texto, presupuesto local y ZIP de la carpeta privada. No es factura fiscal.
- NFC, fondo de pantalla, pantalla encendida mientras Aura sigue abierta, desinstalación por la pantalla del sistema, widget y atajo del panel rápido.
- Bóveda y TOTP cifrados, contraseña local, Pwned Passwords por prefijo de hash, Safe Browsing y VirusTotal por hash si usted pone la clave.
- SOS por SMS a contactos que usted guardó, con la ubicación aproximada y una sola confirmación.
- Brújula, presión, pasos desde el arranque, sonómetro sin calibrar y una observación corta de caída con la app abierta.
- Claves de YouTube, Telegram, GitHub, Home Assistant y webhook solo en el teléfono. Cada escritura pide confirmación.
- La 1.4 no cerraba el encargo. El texto que lo decía quedó corregido.

## 1.4.0 — 3 de diciembre de 2026

Trabajo local, borradores, estudio y exportación. Sin publicación en redes y sin plataformas externas.

- Clientes y trabajos con el monto que usted anota. Cobrar solo cambia el estado y pide confirmación.
- Horas por marca de inicio y de fin. El tiempo es esa diferencia.
- Resumen por moneda, sin conversión.
- Borradores de texto con conteo de palabras y minutos a 200 por minuto.
- Tarjetas de estudio y repaso SM-2.
- Enlaces http o https y CSV por la hoja de compartir, ambos con confirmación.
- Compartir un texto también pide confirmación.

## 1.3.0 — 3 de diciembre de 2026

Cámara, ubicación aproximada y postura de seguridad. Nada de esto es un antivirus ni una publicación en redes.

- Lista de cámaras con cara, flash y distancias focales. Sin descripción inventada de la imagen.
- Foto con confirmación. Se queda en el teléfono y se informan el tamaño y la resolución.
- Ubicación aproximada, lugares guardados en la base local, distancia en línea recta y enlace al mapa. Sin seguimiento en segundo plano.
- Postura de seguridad con bloqueo, cifrado, depuración, parche, biometría, VPN, DNS privado y tipo de Wi-Fi cuando Android lo entrega. El puntaje omite lo que falta. No lee Play Protect.

## 1.2.0 — 3 de diciembre de 2026

Salud del sistema, accesibilidad y automatización local.

- Tarjeta de sistema con el estado térmico, la corriente y el tiempo de carga que Android entrega, el tiempo encendido, la pantalla, la versión y el tamaño del APK. Esas cifras no alteran el puntaje 0-100.
- Lista de sensores por nombre, sin lecturas inventadas.
- Estado de accesibilidad: escala de texto, animación, TalkBack, contraste y servicios activos. El tamaño del texto del sistema se cambia solo con permiso y confirmación.
- Lectura del texto visible de la ventana actual, con confirmación y sin guardarlo. Si el servicio se activó en una versión anterior, hay que desactivarlo y activarlo de nuevo.
- Rutinas locales (presets Noche y Ahorro, o pasos propios). Se confirman al guardar, al ejecutar y al borrar. Si la batería baja del umbral al abrir Aura, se avisa y no se ejecutan solas.
- Aura no publica en redes. Si se lo piden, lo dice y, como mucho, abre la hoja de compartir para que usted elija.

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
