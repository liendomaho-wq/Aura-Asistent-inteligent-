import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as datos_zona;
import 'package:timezone/timezone.dart' as tz;

import 'app.dart';
import 'features/settings/ajustes.dart';
import 'features/voice/estado_aura.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final avisos = FlutterLocalNotificationsPlugin();
  await _prepararZonaYAvisos(avisos);
  final prefs = await SharedPreferences.getInstance();
  const seguro = FlutterSecureStorage();
  final repositorio = RepositorioAjustes(prefs, seguro);
  final ajustes = await repositorio.cargar();
  runApp(ProviderScope(
    overrides: [
      repositorioAjustesProvider.overrideWithValue(repositorio),
      ajustesInicialesProvider.overrideWithValue(ajustes),
      avisosProvider.overrideWithValue(avisos),
    ],
    child: const AppAura(),
  ));
}

Future<void> _prepararZonaYAvisos(FlutterLocalNotificationsPlugin avisos) async {
  datos_zona.initializeTimeZones();
  try {
    final info = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(info.identifier));
  } catch (_) {
    try {
      tz.setLocalLocation(tz.getLocation('America/Caracas'));
    } catch (_) {
      tz.setLocalLocation(tz.UTC);
    }
  }
  await initializeDateFormatting('es');
  await avisos.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    ),
  );
}
