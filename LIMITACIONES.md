# Limitaciones de la versión 1.0

Esto es lo que Aura no hace, o hace solo en parte, y por qué. No hay funciones simuladas: si un dato no existe, la pantalla lo dice.

## Teléfono y Android

- El objetivo es Android 14. `minSdk` es 26 (Android 8.0) y `targetSdk` es 34. `compileSdk` es 37 porque `permission_handler` y `androidx.core` 1.19 no compilan con un SDK menor. Compilar contra un SDK más nuevo no cambia el comportamiento en Android 14.
- No hay servicio en primer plano. La voz funciona mientras la app está abierta. Los recordatorios usan el programador de alarmas y notificaciones, no un servicio permanente.
- No se pide `QUERY_ALL_PACKAGES`. Aura solo ve las apps que tienen un icono de inicio.
- La accesibilidad no lee el contenido de otras apps (`canRetrieveWindowContent` es false). Sirve para acciones globales: bloquear, notificaciones, ajustes rápidos, recientes, inicio, atrás y captura. En Android 14 una app instalada fuera de Play Store no puede activarla hasta que usted permita los ajustes restringidos.
- El acceso a notificaciones tampoco se puede activar sin ese paso. Aura lee las notificaciones activas para resumirlas y no las guarda en disco. Si el servicio no está conectado, lo dice.
- El permiso de dibujar encima se explica y se puede abrir. La versión 1.0 no muestra un botón flotante. Eso queda para una versión posterior.
- El administrador del dispositivo solo puede bloquear la pantalla. No borra datos ni impone otras políticas.
- El modo no molestar solo cambia si Android concede `ACCESS_NOTIFICATION_POLICY`.
- Sin el permiso de escribir ajustes del sistema, el brillo cambia únicamente dentro de Aura, no en todo el teléfono.
- Sin alarmas exactas, el recordatorio se programa de forma aproximada y Aura lo dice. No se usa `USE_EXACT_ALARM`.
- La huella se pide además del diálogo. Si no hay biometría configurada, vale el diálogo y se muestra un aviso. No se finge que la huella se comprobó.
- La temperatura de la batería solo aparece si Android la entrega en `ACTION_BATTERY_CHANGED`.

## Voz

- El reconocimiento usa el motor de voz de Android. Si no está instalado, hay que escribir.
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
- La traducción y el OCR son de ML Kit, en el teléfono. El primer uso de un idioma descarga el modelo. El APK release pesa unos 157 MB por esas bibliotecas. Idiomas de traducción: español, inglés, portugués, francés, italiano y alemán.
- El calendario y los contactos se leen con los contratos de Android (`CalendarContract` y `ContactsContract`). No se usan `device_calendar` ni `flutter_contacts`: el primero no compila con las versiones actuales de `timezone` y el segundo cambió su API de forma incompatible.
- `sqlite3_flutter_libs` no se incluye: desde sqlite3 3 la base usa sus propios binarios.

## Lo que esta versión no incluye

Las fases posteriores (voz siempre activa «Oye Aura», botón flotante, automatización, cámara avanzada, ciberseguridad, trabajo freelance) no están implementadas. La app está partida en funciones y herramientas para poder crecer en el mismo proyecto, pero esas funciones no existen todavía y no hay botones que finjan tenerlas.
