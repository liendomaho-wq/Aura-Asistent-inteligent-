# Limitaciones Reales

- **Operaciones sin Root**: Aura opera en el marco de seguridad estándar de Android 14. No se ejecutan parches ni modificaciones de bajo nivel al kernel o a la partición de sistema.
- **Lectura de RAM y Almacenamiento**: La lectura de consumo por proceso o consumo exacto de RAM de aplicaciones de terceros no está permitida por Android sin permisos especiales de depuración ADB. Se muestran estimaciones de memoria libre global del sistema provistas por la plataforma.
- **Control de Brillo**: Requiere la concesión explícita del permiso del sistema `WRITE_SETTINGS` (`android.permission.WRITE_SETTINGS`). En caso de no ser concedido, la aplicación redirige al panel correspondiente del sistema.
- **Servicios en Primer Plano (Android 14)**: Declarados rigurosamente bajo la especificación `foregroundServiceType` requerida por Google Play. No se ejecutan servicios ocultos ni evasivos.
- **Clima y Geolocalización**: El servicio de clima utiliza la API pública de Open-Meteo. La geolocalización solo se activa tras otorgar el permiso correspondiente; en caso contrario, se ofrece búsqueda manual por ciudad.
