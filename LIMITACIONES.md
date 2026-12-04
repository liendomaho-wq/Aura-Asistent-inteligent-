# Limitaciones de la versión 1.5

Esto es lo que Aura no hace, o hace solo en parte, y por qué. No hay funciones simuladas: si un dato no existe, la pantalla lo dice.

## Lo que la 1.5 no puede hacer

- Conversación de audio simultánea con Gemini. El micrófono lo usan Vosk o el reconocimiento del teléfono. No hay un canal duplex.
- Whisper no va en el APK. La transcripción offline sigue siendo Vosk.
- Android no dice qué otra app usa el micrófono o la cámara.
- No hay ubicación en segundo plano ni geovalla con Aura cerrada. Un SMS de ubicación es un envío único, con confirmación.
- No hay Health Connect. Los pasos, si el sensor existe, son el contador desde el último arranque.
- No hay ping ICMP. La red mide HTTP, varias muestras y la señal Wi-Fi si Android la da, sin el nombre de la red.
- No se pide ver todas las apps del sistema. El permiso de cámara o SMS se lista solo en apps con icono.
- El contraste alto se lee. Escribirlo exigiría un permiso que una app normal no tiene.
- No se apaga el teléfono, no se lee Play Protect, no se abre la base de WhatsApp, no hay API de Workana, no hay factura fiscal ni pasarela de pago.
- No se publica en redes. Un borrador puede ir a la hoja de compartir si usted confirma.
- No hay emisor de infrarrojo, medidor de sonido de laboratorio, ni recorte de documentos. El sonómetro es una amplitud corta y lo dice.
- No se describe la galería entera ni hay una capa de traducción sobre la cámara en vivo. Una foto se lee y se traduce si usted la toma.
- No se sube un respaldo a Drive en silencio. El archivo cifrado se comparte y usted elige dónde guardarlo. En otro teléfono no se abre: la clave es de este.
- No hay MQTT. Home Assistant, si usted pone URL y token, usa su API REST.
- Colgar suele fallar si Aura no es el marcador predeterminado. Se dice el motivo.
- Los ciclos de batería solo aparecen si Android 14 los entrega. Si no, no se estiman.
- Los días hasta llenar el almacenamiento salen de dos mediciones reales. Con una sola, no hay fecha.
- El historial de uso solo tiene los días en que usted pidió guardarlo.
- El aviso de las 8 no incluye la lista de tareas. El Pomodoro avisa al terminar la fase; el reloj de la pantalla se detiene si la cierra.
- VirusTotal, Safe Browsing, YouTube, Telegram, GitHub, el webhook y Home Assistant no hacen nada hasta que usted escribe la clave o la URL en Ajustes.

## Teléfono y Android

- El objetivo es Android 14. `minSdk` es 26 (Android 8.0) y `targetSdk` es 34. `compileSdk` es 37 porque `permission_handler` y `androidx.core` 1.19 no compilan con un SDK menor. Compilar contra un SDK más nuevo no cambia el comportamiento en Android 14.
- Desde la 1.1 hay un servicio en primer plano, solo cuando usted activa «Oye Aura». La notificación dice que Aura está atenta. Si Android cierra el proceso, la frase deja de oírse hasta que vuelva a activarla. El reconocimiento de la orden, después de la frase, sigue usando el motor de voz del teléfono y no puede compartir el micrófono con Vosk: Aura pausa uno para usar el otro.
- No se pide `QUERY_ALL_PACKAGES`. Aura solo ve las apps que tienen un icono de inicio.
- La accesibilidad hace acciones globales: bloquear, notificaciones, ajustes rápidos, recientes, inicio, atrás y captura. Desde la 1.2 también puede leer el texto visible, solo cuando usted lo confirma, y no lo guarda. En Android 14 una app instalada fuera de Play Store no puede activarla hasta que usted permita los ajustes restringidos.
- El acceso a notificaciones tampoco se puede activar sin ese paso. Aura lee las notificaciones activas para resumirlas y no las guarda en disco. Si el servicio no está conectado, lo dice.
- El botón flotante solo aparece si concedió dibujar encima y activó «Oye Aura». Sin el permiso, la escucha puede seguir con la notificación, pero el botón no se dibuja.
- El administrador del dispositivo solo puede bloquear la pantalla. No borra datos ni impone otras políticas.
- El modo no molestar solo cambia si Android concede `ACCESS_NOTIFICATION_POLICY`.
- Sin el permiso de escribir ajustes del sistema, el brillo cambia únicamente dentro de Aura, no en todo el teléfono.
- Sin alarmas exactas, el recordatorio se programa de forma aproximada y Aura lo dice. No se usa `USE_EXACT_ALARM`.
- La huella se pide además del diálogo. Si no hay biometría configurada, vale el diálogo y se muestra un aviso. No se finge que la huella se comprobó.
- La temperatura de la batería solo aparece si Android la entrega en `ACTION_BATTERY_CHANGED`.

## Voz

- «Oye Aura» usa Vosk con el modelo `vosk-model-small-es-0.42`, descargado de `https://alphacephei.com/vosk/models/vosk-model-small-es-0.42.zip`. Sin red la primera vez, no hay palabra de activación. La gramática incluye «oye aura», «hola aura» y `[unk]`. No es un reconocedor de cualquier frase en segundo plano.
- Porcupine no se usa: pide una clave de pago.
- La conversación simultánea con Gemini (los dos hablan a la vez) no está. El seguimiento es por turnos: Aura escucha, responde y vuelve a escuchar.
- El botón del auricular llega a Aura solo mientras su notificación de escucha es la sesión de medios activa. Si otra aplicación tiene la música, el botón es de esa aplicación.
- Como asistente predeterminado, Aura abre la app y escucha. El `RecognitionService` que Android exige no transcribe: responde con un error. En algunos teléfonos una app instalada fuera de Play Store no aparece en la lista y no se puede forzar.
- El reconocimiento de la orden usa el motor de voz de Android. Si no está instalado, hay que escribir.
- Se prefiere una voz española que el motor marque como femenina. Si el teléfono no informa el género, se usa la primera voz en español, o `es-ES`, y se dice.
- El susurro nocturno (22:00 a 07:00, configurable) baja volumen y velocidad de la voz del teléfono. La voz de Gemini, si se activa, no aplica ese susurro: si falla, se vuelve a la voz del teléfono y se avisa.
- El identificador del modelo de voz de Gemini es configurable porque Google cambia los nombres. El valor inicial es `gemini-2.5-flash-preview-tts`. Si ese modelo ya no existe, cámbielo en Ajustes.
- `flutter_tts` todavía aplica el plugin de Kotlin de Gradle. La compilación actual avisa. Una versión futura de Flutter puede fallar hasta que el plugin se actualice.

## Motores de IA

- Sin clave, Aura no inventa una respuesta de chat. Resuelve hora, batería, linterna, cálculos y el resto de órdenes locales, y explica que falta la clave.
- Gemini es el motor principal. El modelo inicial es `gemini-flash-latest`. Puede escribir otro, por ejemplo `gemini-3.8-flash`, si su clave lo admite.
- OpenRouter solo entra si Gemini devuelve 429, 408, un error 5xx o se agota el tiempo, y solo si hay clave. Un 404 (modelo mal escrito) no se respalda. Solo se usan modelos cuyo identificador contiene `:free` y cuyo precio publicado de entrada y de salida es cero. Si no hay ninguno, se dice.
- Ollama no viene instalado. La URL inicial es `http://127.0.0.1:11434`. En un teléfono eso solo responde si usted ejecuta Ollama (por ejemplo con Termux) o si apunta la URL a otro equipo de su red. Modelos sugeridos, no descargados: `qwen2.5:1.5b`, `gemma2:2b`, `llama3.2:3b`. Son lentos en un teléfono de 8 GB. Si no hay servidor, Aura no inventa la respuesta.
- Cuando la respuesta sale del teléfono, la pantalla lo dice. Se envían el mensaje y el contexto reciente descifrado. Las claves no se envían al modelo ni se escriben en el registro.
- OpenCode no está integrado. Es una herramienta de desarrollo, no un motor de la app.

## Datos que no son oficiales ni de laboratorio

- El dólar sale de `https://ve.dolarapi.com/v1/dolares/oficial` (campo `promedio`) y, si falla, de `https://bcv.today/api/v1/rate.json` (campo `USD`). Ninguna es la API del Banco Central. La tarjeta lo dice. Si ambas fallan, no se inventa una tasa. Un gasto en bolívares se guarda igual; el equivalente en dólares solo aparece si la tasa se pudo consultar en ese momento.
- El clima es Open-Meteo, con la ubicación aproximada (solo `ACCESS_COARSE_LOCATION`) o con la ciudad que usted diga. Si niega la ubicación, pida «clima en Maracaibo».
- La búsqueda cita Wikipedia en español y, si no hay artículo, la respuesta instantánea de DuckDuckGo. No es una búsqueda web completa.
- El diagnóstico de red mide latencia HTTP (no un ping ICMP) y una sola descarga corta de 200 KB. No es un test de velocidad de laboratorio. La IP es la local de la interfaz, no la IP pública.
- La traducción y el OCR son de ML Kit, en el teléfono. El primer uso de un idioma descarga el modelo. El APK release de la 1.4 pesa unos 209 MB: ML Kit, el lector de PDF y Vosk. El modelo de «Oye Aura» no va dentro del APK; se descarga aparte. Idiomas de traducción: español, inglés, portugués, francés, italiano y alemán.
- El calendario y los contactos se leen con los contratos de Android (`CalendarContract` y `ContactsContract`). No se usan `device_calendar` ni `flutter_contacts`: el primero no compila con las versiones actuales de `timezone` y el segundo cambió su API de forma incompatible.
- `sqlite3_flutter_libs` no se incluye: desde sqlite3 3 la base usa sus propios binarios.

## Comunicación y productividad (1.1)

- El resumen de chats es el texto visible de las notificaciones activas, agrupado por aplicación. No lee la base de datos de WhatsApp ni de ninguna otra app. La respuesta rápida solo sale si esa notificación trae un campo de respuesta de Android, y pide confirmación.
- Gmail solo crea borradores (`users/me/drafts`, alcance `gmail.compose`). No hay envío. Sin el cliente OAuth de Android registrado por el dueño (paquete `com.aura.asistente` y la huella SHA-1 del certificado instalado), el inicio de sesión falla y la pantalla lo dice. El identificador de cliente web, si hace falta, se escribe en Ajustes; no va en el repositorio.
- El filtro de llamadas aplica las reglas que usted guarda (números, y llamadas sin número si lo pide). No hay lista de spam. Guardar la regla pide confirmación. Hasta que Android conceda el rol de filtro, las reglas no rechazan llamadas. Si el teléfono no ofrece ese rol, se dice.
- El registro de llamadas pide `READ_CALL_LOG`. Si lo niega, la lista no aparece.
- Las notas por significado usan `gemini-embedding-001` con su clave. Si no hay clave, el modelo responde mal o no hay vectores, la búsqueda es por palabras y se dice. No se inventan vectores.
- El Pomodoro corre mientras su pantalla está abierta. Al cambiar de fase avisa con una notificación. No sigue contando si cierra esa pantalla.
- El resumen y el briefing son la misma tarjeta, armada al pedirla: tareas, hábitos de hoy, recordatorios y batería. El clima no entra ahí. El aviso de las 8, si lo pide, dice que abra Aura y no incluye la lista de tareas.
- Un PDF sin capa de texto (un escaneo) no se resume. Use la lectura de imagen. El resumen de Gemini, si hay clave, usa solo el texto extraído y se corta si el archivo es muy largo.
- El acta es la transcripción de Vosk más un encabezado. No identifica quién habla y no pide al modelo que invente acuerdos. Si el modelo de voz no está descargado, no hay transcripción.
- El explorador muestra la carpeta privada de Aura, no todo el teléfono. No se pide `MANAGE_EXTERNAL_STORAGE`. Un PDF de Descargas entra por el selector o al compartirlo hacia Aura.
- La música se controla si alguna app publica una sesión y Aura tiene el acceso a notificaciones. Si no hay sesión, se dice.
- Compartir hacia Aura acepta texto, PDF y audio. El audio se guarda; la transcripción se hace al grabar o al pedirle un acta, no se finge al recibirlo.

## Salud, accesibilidad y rutinas (1.2)

- El estado térmico, la corriente y el tiempo restante de carga son los que Android entrega. Si un valor no viene, no se estima. El signo de la corriente depende del fabricante. El puntaje 0-100 no usa estas cifras.
- La lista de sensores son nombres. Aura no muestra una lectura de acelerómetro o giroscopio que no haya medido.
- Leer la pantalla exige el servicio de accesibilidad y una confirmación. El texto no se guarda. No es un lector de toda la interfaz ni de apps que no exponen texto. Tras actualizar desde la 1.1 hay que volver a activar el servicio, porque ahora sí puede leer el texto visible.
- Una rutina solo abre ajustes o apps, cambia volumen o linterna, activa no molestar o lanza una acción global. No envía SMS, no llama, no comparte y no publica. Si un paso falla, los siguientes no se fingen. El aviso por batería baja ocurre al abrir Aura, no como un vigilante permanente, y pide confirmación.
- No hay conexión con Instagram, X, Facebook ni TikTok. La hoja de compartir solo se abre si usted pulsa el botón.

## Cámara, ubicación y seguridad (1.3)

- La lista de cámaras sale de `CameraManager`. No hay detección de objetos, de rostros ni una descripción de la escena. La foto informa bytes y resolución; no se sube. El texto de una imagen sigue siendo el OCR de ML Kit, en el teléfono, por «lee esto».
- La ubicación es aproximada (`ACCESS_COARSE_LOCATION`, precisión baja). La tarjeta muestra los metros que reporta el teléfono. No hay `ACCESS_BACKGROUND_LOCATION` ni un rastreo continuo. Borrar un lugar pide confirmación. La distancia es línea recta (haversine), no calles ni tráfico. «Abrir en el mapa» entrega un enlace `geo:` a la app de mapas que usted elija; Aura no publica el punto.
- El puntaje de seguridad solo usa bloqueo, cifrado, depuración USB, opciones de desarrollador y antigüedad del parche, y deja fuera el factor que Android no informó. No cambia el puntaje de salud 0-100. No es un antivirus. Play Protect no se puede leer con una API pública, y Aura lo dice. El nombre de la red Wi-Fi no se muestra. El tipo de seguridad del Wi-Fi solo aparece en Android 12 o superior y solo si el sistema lo entrega; si falta el permiso, se dice que no se pudo leer. La VPN es la de la red activa, no un historial. El DNS privado se lee del ajuste del sistema; el botón abre la red inalámbrica, que es donde está ese ajuste.

## Trabajo, textos, estudio y enlaces (1.4)

- Un cliente, un trabajo y un monto existen solo porque usted los escribió. Aura no consulta Workana, Fiverr, PayPal ni un banco. Marcar cobrado cambia una palabra en la base local; no hay un pago. El texto de presupuesto no es una factura fiscal y no se envía solo.
- Las horas son la diferencia entre el inicio y el fin guardados. No hay un servicio que cuente en segundo plano. Si pasan más de 24 horas, se dice y se guarda esa diferencia.
- El resumen no convierte USD y VES. Las monedas que no sean esas dos no entran en la suma.
- Un borrador es texto local. Contar palabras parte por espacios. Los minutos de lectura asumen 200 palabras por minuto y lo dicen. No hay un generador de artículos ni un calendario editorial.
- Las tarjetas de estudio salen de lo que usted escribe. No se descarga un curso. «La sabía» vale 5 y «no la sabía» vale 1 en SM-2; no hay una nota intermedia que usted no haya dado. La respuesta se muestra después de responder.
- Un enlace guardado tiene que ser http o https. No se aceptan otros esquemas, no se lee la página y no se guarda una sesión. Abrirlo pide confirmación y sale de Aura.
- Exportar arma un CSV y abre la hoja de compartir. Las tarjetas exportadas incluyen la respuesta, y el diálogo lo dice. Compartir un texto cualquiera también pide confirmación. Aura no elige la app de destino y no publica en redes.

## Lo que el encargo completo deja fuera

La conversación de audio simultánea con Gemini no está. Tampoco un antivirus, la lectura de Play Protect, el seguimiento de ubicación en segundo plano, la descripción de una foto, ni la conexión con Instagram, X, Facebook, TikTok, plataformas de freelance, pasarelas de pago o facturación fiscal. No hay botones que finjan tenerlas.
