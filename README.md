# Aura Asistente Inteligente

Asistente personal para el teléfono de Yovany Moreno. Habla en español, de usted, y no simula lo que el teléfono no puede hacer.

La versión 1.0 cubre la conversación, la hora, la batería, la salud del equipo, el clima, las notas, los recordatorios, el calendario, el control del teléfono, las llamadas y los SMS con confirmación, la traducción, la lectura de texto y de códigos QR, la calculadora, la búsqueda con fuente, el dólar en Venezuela, los gastos, el diagnóstico de red y las notificaciones activas.

La versión 1.1 añade «Oye Aura» (Vosk, sin clave de pago), el seguimiento por turnos, el botón flotante, el auricular, la guía de asistente predeterminado, la respuesta y el resumen de notificaciones, los borradores de Gmail, el filtro y el registro de llamadas, las notas por significado, las tareas, el Pomodoro, los hábitos, el resumen, los PDF con texto, las actas, los archivos privados de Aura, el control de la música, la grabación con transcripción y compartir hacia y desde Aura.

La versión 1.2 añade la salud extendida del sistema, el estado de accesibilidad, la lectura del texto visible con confirmación, las rutinas locales y el rechazo explícito a publicar en redes.

La versión 1.3 añade la lista de cámaras, una foto que se queda en el teléfono, la ubicación aproximada con lugares guardados y la postura de seguridad que Android sí informa. No es un antivirus y no publica en redes.

La versión 1.4 añade clientes y trabajos locales, horas por marcas de inicio y fin, borradores de texto, tarjetas de estudio, enlaces http o https y exportación CSV por la hoja de compartir. Nada de eso se publica solo ni se sincroniza con una plataforma.

La versión 1.5 completa lo que el teléfono permite de las cinco fases: SMS con permiso, PDF de texto, contactos, NFC, Bluetooth emparejado, widget, atajo del panel rápido, bóveda y TOTP cifrados, consultas con clave que usted escribe, y un no claro cuando Android no entrega el dato. No es el cierre de un catálogo de 205 funciones: varias siguen siendo imposibles sin root o sin una política de Google, y están en [LIMITACIONES.md](LIMITACIONES.md).

## Estado

Aura 1.5.0 no cierra el catálogo. Cada respuesta que puede medirse sale del teléfono, de una API pública o de un dato que usted escribió. Si falta un permiso o una clave, la tarjeta lo dice.

| Versión | Qué quedó |
| --- | --- |
| 1.0 | Conversación, hora, batería, salud 0-100, clima, notas, recordatorios, calendario, control del teléfono, llamadas y SMS con confirmación, traducción, OCR, QR, calculadora, búsqueda con fuente, dólar, gastos, red y notificaciones |
| 1.1 | «Oye Aura», seguimiento, botón flotante, auricular, guía de asistente, notificaciones, borradores de Gmail, filtro de llamadas, notas por significado, tareas, Pomodoro, hábitos, resumen, PDF, actas, archivos, música, grabación y compartir |
| 1.2 | Salud extendida del sistema, accesibilidad, lectura de la pantalla con confirmación, rutinas locales y rechazo a publicar en redes |
| 1.3 | Cámaras, foto local, ubicación aproximada, lugares, distancia en línea recta y postura de seguridad |
| 1.4 | Trabajo freelance local, borradores, repaso, enlaces y exportación |
| 1.5 | SMS, PDF, contactos, NFC, Bluetooth, widget, panel rápido, seguridad local, integraciones con su clave y los límites que Android no deja cruzar |

Lo que sigue fuera está en [LIMITACIONES.md](LIMITACIONES.md): conversación de audio simultánea con Gemini, Whisper dentro del APK, antivirus, redes sociales, facturación fiscal, Health Connect y el seguimiento con la app cerrada.

## Instalar el APK desde el teléfono

1. En GitHub, abra la pestaña **Actions** de este repositorio.
2. Entre en **Compilar APK**. Si acaba de unir cambios a `main`, espere a que termine. Si no hay ninguna ejecución, pulse **Run workflow**.
3. Al terminar, abra la ejecución y descargue el artefacto `aura-asistente-apk`.
4. Descomprima el archivo y toque `app-release.apk`.
5. Si Android lo pide, permita instalar apps de este origen.

Si no hay un almacén de claves en los secretos, ese APK está firmado con la clave de depuración. Sirve para uso personal. Un APK firmado después con otra clave no podrá actualizarlo: habrá que desinstalarlo, y se pierden las notas y los ajustes locales.

## Crear el almacén de claves solo con el teléfono

Hace falta Termux. Instálelo desde **F-Droid**, no desde Play Store: la copia de Play Store está abandonada y no sirve.

En Termux:

```sh
pkg update
pkg install openjdk-17
keytool -genkeypair -v \
  -keystore aura.jks \
  -alias aura \
  -keyalg RSA \
  -keysize 2048 \
  -validity 10000
```

Guarde las contraseñas. El alias tiene que ser `aura` si usa el nombre previsto en los secretos.

Codifique el archivo (una sola línea, sin espacios):

```sh
base64 -w 0 aura.jks
```

Copie esa línea. No la pegue en el chat ni en un archivo del repositorio.

En el navegador del teléfono, abra el repositorio en GitHub → **Settings** → **Secrets and variables** → **Actions** → **New repository secret** y cree:

| Secreto | Valor |
| --- | --- |
| `KEYSTORE_BASE64` | la línea que produjo `base64` |
| `KEYSTORE_PASSWORD` | contraseña del almacén |
| `KEY_ALIAS` | `aura` |
| `KEY_PASSWORD` | contraseña de la clave |

Evite saltos de línea dentro de las contraseñas. Vuelva a ejecutar **Compilar APK**. Si los cuatro secretos existen, el APK se firma con ellos. Si falta alguno, se firma con la clave de depuración y la compilación igual termina.

`android/key.properties` y los archivos `.jks` están en `.gitignore`. No los suba.

## Ajustes restringidos (Android 13 y 14)

Una app instalada fuera de Play Store no puede activar Accesibilidad ni el acceso a notificaciones hasta que usted lo permita:

1. Ajustes → Aplicaciones → Aura Asistente Inteligente.
2. Toque los tres puntos de arriba a la derecha.
3. Toque **Permitir ajustes restringidos**.
4. Vuelva a Aura → Permisos especiales y abra el permiso.

La misma guía está dentro de la app, en **Permisos especiales**.

## Motores

Las claves se escriben en la app, en Ajustes o en la bienvenida. Se guardan en el almacén seguro de Android. No van en el repositorio.

- **Sin clave.** La hora, la batería, la linterna, el volumen, el brillo, las notas, los cálculos y el resto de órdenes locales funcionan. El chat no inventa una respuesta.
- **Gemini.** Clave de Google AI Studio. Es el motor principal. El modelo inicial es `gemini-flash-latest`. Si su clave admite otro, escríbalo en Ajustes (por ejemplo `gemini-3.8-flash`).
- **OpenRouter.** Clave opcional. Solo se usa si Gemini responde 429, 408, un error 5xx o se agota el tiempo. Solo entran modelos cuyo nombre contiene `:free` y cuyo precio publicado es cero.
- **Ollama.** Interruptor **Offline** en la pantalla principal. La URL inicial es `http://127.0.0.1:11434`. En el teléfono solo responde si Ollama está en marcha (Termux u otro equipo de su red). Modelos sugeridos: `qwen2.5:1.5b`, `gemma2:2b`, `llama3.2:3b`. Son lentos. Si no hay servidor, Aura lo dice y no inventa la respuesta.

Cuando el texto sale del teléfono, la pantalla lo indica. La copia local de la conversación va cifrada.

## Versión 1.1 en el teléfono

- **Oye Aura.** El interruptor de la pantalla principal descarga la primera vez el modelo español (unos 40 MB) y muestra una notificación. Mientras esa notificación siga, Aura puede oír la frase. El botón flotante pide el permiso de dibujar encima.
- **Seguimiento.** Diga «modo seguimiento». Aura escucha, responde y vuelve a escuchar. «Gracias Aura» lo detiene. No es una conversación simultánea con Gemini.
- **Asistente predeterminado.** Menú → Asistente predeterminado. La ruta habitual es Ajustes → Aplicaciones → Apps predeterminadas → Asistente digital. Si el teléfono no lista una app instalada a mano, Aura no puede forzarlo.
- **Gmail, solo borradores.** Aura nunca envía el mensaje. Para que el inicio de sesión funcione:
  1. Entre en [Google Cloud Console](https://console.cloud.google.com) y cree un proyecto.
  2. Active la API de Gmail.
  3. En la pantalla de consentimiento, añada su cuenta como usuario de prueba y el alcance `https://www.googleapis.com/auth/gmail.compose`. No añada `gmail.send`.
  4. Cree un cliente OAuth de tipo **Android** con el paquete `com.aura.asistente` y la huella SHA-1 del certificado con el que instaló el APK (la de depuración, si el APK de Actions no usó su almacén).
  5. Si Google se lo pide, cree también un cliente de tipo **Web** y pegue ese identificador en Ajustes, campo «Cliente de Google».
- **Filtro de llamadas.** Aura abre el diálogo del rol. Hasta que lo conceda, las reglas no rechazan llamadas. No hay una lista de spam: solo los números que usted guarde.
- **PDF y actas.** El PDF tiene que tener texto seleccionable. La transcripción de una reunión necesita el mismo modelo de «Oye Aura» y no distingue voces.

## Versión 1.2

- **Sistema.** Pida «salud completa». Verá térmico, corriente, pantalla y tiempo encendido solo si Android los entrega.
- **Pantalla.** «Lee la pantalla» pide confirmación. Si Accesibilidad se activó en la 1.1, desactívela y actívela otra vez.
- **Rutinas.** Menú → Rutinas. Noche baja el volumen y pide no molestar. Ahorro apaga la linterna y abre el ahorro de batería. Nada se ejecuta solo.
- **Redes.** Aura no publica. Si lo pide, se lo dice.

## Versión 1.3

- **Cámaras.** «Qué cámaras tengo» lista cara, flash y distancias focales. No describe lo que ven.
- **Foto.** «Toma una foto» pide confirmación, abre la cámara y dice tamaño y resolución. La imagen no se envía. Para leer texto impreso siga usando «lee esto».
- **Lugares.** «Dónde estoy» usa la ubicación aproximada y dice la precisión. «Guarda este lugar como casa» lo deja en el teléfono. «A cuánto estoy de casa» es línea recta, no una ruta. Menú → Lugares. No hay seguimiento en segundo plano.
- **Seguridad.** «Seguridad del teléfono» junta bloqueo, cifrado, depuración USB, parche, biometría, VPN, DNS privado y el tipo de Wi-Fi si Android lo da. El puntaje omite lo que no se midió. No lee Play Protect y no busca malware. Los botones abren el ajuste correspondiente. El DNS privado está dentro de la red inalámbrica: Android no tiene una pantalla pública solo para eso.

## Versión 1.4

- **Trabajo.** Menú → Trabajo. «Nuevo cliente María». «Nuevo trabajo logo para María por 50 dólares». «Empieza a contar horas de logo» y «cierra horas de logo» guardan la diferencia entre las dos marcas. «Cobrar el trabajo logo» solo cambia el estado. «Cuánto me deben» suma por moneda, sin convertir.
- **Borradores.** Menú → Borradores. «Nuevo borrador título: texto». El conteo de palabras y los minutos usan 200 palabras por minuto. No se publican.
- **Estudio.** Menú → Estudio. «Nueva tarjeta capital de Francia | París». «Repasar», luego «la sabía» o «no la sabía». El siguiente día sale del algoritmo SM-2.
- **Enlaces y CSV.** «Guarda el enlace portafolio https://…» solo acepta http o https. «Abre el enlace portafolio» pide confirmación. «Exporta los gastos» (también clientes, trabajos, lugares, borradores, tarjetas o enlaces) abre la hoja de compartir si usted confirma. Compartir cualquier texto también pide confirmación.

## Compilar en un equipo, si algún día tiene uno

Hace falta Flutter estable y el SDK de Android. Java 21.

```sh
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

El APK queda en `build/app/outputs/flutter-apk/app-release.apk`.

## Android

| | |
| --- | --- |
| Identificador | `com.aura.asistente` |
| Mínimo | Android 8.0 (API 26) |
| Objetivo | Android 14 (API 34), el Tecno POVA 5 |
| Compilación | API 37, exigida por las bibliotecas; no cambia el comportamiento en Android 14 |

Los detalles de lo que no hace esta versión están en [LIMITACIONES.md](LIMITACIONES.md). El historial está en [CHANGELOG.md](CHANGELOG.md).
