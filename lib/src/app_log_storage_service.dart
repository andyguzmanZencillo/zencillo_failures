import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

enum LogLevel {
  info,
  warning,
  error,
  debug,
}

enum TypeOperationCapturador {
  card(
    id: '1',
    nombre: 'Tarjeta',
  ),
  canastilla(
    id: '2',
    nombre: 'Canastilla',
  ),
  autorizacion(
    id: '3',
    nombre: 'Autorización',
  ),
  turno(
    id: '4',
    nombre: 'Turno',
  ),
  none(
    id: '0',
    nombre: 'Ninguno',
  );

  final String id;
  final String nombre;

  const TypeOperationCapturador({
    required this.id,
    required this.nombre,
  });
}

class AppLogStorageService {
  static const String _keyLastLog = 'last_log';
  static const String _keyLogHistory = 'log_history';

  static Future<void> saveLog({
    required String message,
    LogLevel level = LogLevel.info,
    TypeOperationCapturador typeOperationCapturador =
        TypeOperationCapturador.none,
    String? tag,
    dynamic data,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final currentList = prefs.getStringList(_keyLogHistory) ?? [];

      final log = {
        'message': message,
        'level': level.name,
        'typeOperation': typeOperationCapturador.id,
        'tag': tag,
        'timestamp': DateTime.now().toIso8601String(),
        'data': _convertValue(data),
      };

      final encoded = jsonEncode(log);

      currentList.add(encoded);

      await prefs.setString(_keyLastLog, encoded);
      await prefs.setStringList(_keyLogHistory, currentList);
    } catch (_) {}
  }

  static Future<String> getLogsAsJsonReport({
    required String companiaId,
    required String nombreCompania,
    required String centroVentaId,
    required String nombreCentroVenta,
    required String idCentroVentaFacturacion,
    required String idCentroVentaConsolidador,
    required String idPuntoVentaFacturacion,
    required String idPuntoVentaConsolidador,
    required String nombrePuntoVenta,
    required String isla,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final currentList = prefs.getStringList(_keyLogHistory) ?? [];

      final registros = currentList.map((item) {
        try {
          return jsonDecode(item);
        } catch (_) {
          return {
            'message': item,
            'level': LogLevel.info.name,
            'typeOperation': TypeOperationCapturador.none.id,
            'tag': null,
            'timestamp': null,
            'data': null,
          };
        }
      }).toList();

      final report = {
        'cabecera': {
          'companiaId': companiaId,
          'nombreCompania': nombreCompania,
          'idCentroVentaFacturacion': idCentroVentaFacturacion,
          'idCentroVentaConsolidador': idCentroVentaConsolidador,
          'centroVentaId': centroVentaId,
          'nombreCentroVenta': nombreCentroVenta,
          'idPuntoVentaFacturacion': idPuntoVentaFacturacion,
          'idPuntoVentaConsolidador': idPuntoVentaConsolidador,
          'nombrePuntoVenta': nombrePuntoVenta,
          'isla': isla,
          'fechaGeneracion': DateTime.now().toIso8601String(),
        },
        'registros': registros,
      };

      return const JsonEncoder.withIndent('  ').convert(report);
    } catch (_) {
      return '{"error": "No se pudieron obtener los logs"}';
    }
  }

  static Future<String?> getLastLog() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_keyLastLog);
    } catch (_) {
      return null;
    }
  }

  static Future<List<String>> getLogHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getStringList(_keyLogHistory) ?? [];
    } catch (_) {
      return [];
    }
  }

  static Future<void> clearLogs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_keyLastLog);
      await prefs.remove(_keyLogHistory);
    } catch (_) {}
  }

  static dynamic _convertValue(dynamic value) {
    if (value == null) return null;

    if (value is String || value is num || value is bool) {
      return value;
    }

    if (value is List) {
      return value.map(_convertValue).toList();
    }

    if (value is Map) {
      return value.map((k, v) => MapEntry(k, _convertValue(v)));
    }

    try {
      return value.toJson();
    } catch (_) {}

    return value.toString();
  }
}
