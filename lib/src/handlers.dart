import 'dart:convert';
import 'dart:io';

import 'package:failures/failures.dart';
import 'package:flutter/services.dart';
import 'package:oxidized/oxidized.dart';

class ErrorLogInfo {
  const ErrorLogInfo({
    required this.errorId,
    required this.code,
  });
  final String errorId;
  final String code;

  String formatMessage(String message) {
    return '$errorId - $code: $message';
  }
}

String _generateErrorId() {
  final now = DateTime.now().microsecondsSinceEpoch.toString();
  return 'ERROR${now.substring(now.length - 6)}';
}

enum ErrorCode {
  notFound('ERR_NOT_FOUND'),
  request('ERR_REQUEST'),
  noInternet('ERR_NO_INTERNET'),
  socket('ERR_SOCKET'),
  result('ERR_RESULT'),
  database('ERR_DATABASE'),
  sql('ERR_SQL'),
  resultCustom('ERR_RESULT_CUSTOM'),
  invalidResolution('ERR_INVALID_RESOLUTION'),
  noResolution('ERR_NO_RESOLUTION'),
  format('ERR_FORMAT'),
  typeError('ERR_TYPE_ERROR'),
  exception('ERR_EXCEPTION'),
  platform('ERR_PLATFORM'),
  unknown('ERR_UNKNOWN');

  final String code;
  const ErrorCode(this.code);
}

Future<Result<T, Failure>> handleExceptions<T>(
  Future<T> Function() action, {
  TypeOperationCapturador typeOperationCapturador =
      TypeOperationCapturador.none,
}) async {
  try {
    final result = await action();
    return Result.ok(result);
  } on NotFoundException catch (e, stack) {
    final log =
        await _logError(e, 'Registro no encontrado', stack, ErrorCode.notFound);

    return Result.err(
      ResultFailure(
        log.formatMessage('Registro no encontrado'),
      ),
    );
  } on RequestException catch (e, stack) {
    final log = await _logError(
      e,
      e.message ?? 'Error en la solicitud',
      stack,
      ErrorCode.request,
    );

    return Result.err(
      RequestFailure(
        erroMessage: log.formatMessage(e.message ?? 'Error en la solicitud'),
      ),
    );
  } on NoInternetException catch (e, stack) {
    final log = await _logError(
      e,
      'Sin conexión a internet',
      stack,
      ErrorCode.noInternet,
    );

    return Result.err(
      ResultFailure(
        log.formatMessage('Sin conexión a internet'),
      ),
    );
  } on SocketException catch (e, stack) {
    final log = await _logError(e, e.message, stack, ErrorCode.socket);

    return Result.err(
      SocketFailure(
        erroMessage: log.formatMessage(e.message),
      ),
    );
  } on ResultException catch (e, stack) {
    final log = await _logError(e, e.message, stack, ErrorCode.result);

    return Result.err(
      ResultFailure(
        log.formatMessage(e.message),
        other: e.other,
        data: e.data,
      ),
    );
  } on DatabaseException catch (e, stack) {
    final log = await _logError(
      e,
      'Database POS: ${e.message}',
      stack,
      ErrorCode.database,
    );

    return Result.err(
      ResultFailureCustom(
        log.formatMessage('Database POS: ${e.message}'),
      ),
    );
  } on SqlException catch (e, stack) {
    final log =
        await _logError(e, 'Error SQL: ${e.message}', stack, ErrorCode.sql);

    return Result.err(
      ResultFailureCustom(
        log.formatMessage('Error SQL: $e'),
      ),
    );
  } on ResultExceptionCustom catch (e, stack) {
    final log = await _logError(e, e.message, stack, ErrorCode.resultCustom);

    return Result.err(
      ResultFailureCustom(
        log.formatMessage(e.message),
      ),
    );
  } on InvalidResolutionException catch (e, stack) {
    final log = await _logError(
      e,
      'Resolución inválida',
      stack,
      ErrorCode.invalidResolution,
    );

    return Result.err(
      ResultFailure(
        log.formatMessage('Resolución inválida'),
      ),
    );
  } on NoResolutionException catch (e, stack) {
    final log = await _logError(e, e.message, stack, ErrorCode.noResolution);

    return Result.err(
      NoResolutionFailure(
        log.formatMessage(e.message),
      ),
    );
  } on FormatException catch (e, stack) {
    final log = await _logError(
      e,
      'Formato inválido: ${e.message}',
      stack,
      ErrorCode.format,
    );

    return Result.err(
      ResultFailure(
        log.formatMessage('Formato inválido: ${e.message}'),
      ),
    );
  } on TypeError catch (e, stack) {
    final log = await _logError(
      e,
      'TypeError: $e',
      stack,
      ErrorCode.typeError,
    );

    return Result.err(
      ResultFailure(
        log.formatMessage('TypeError: $e'),
      ),
    );
  } on PlatformException catch (e, stack) {
    final message = e.message ?? 'Error desconocido';

    final log = await _logError(
      e,
      message,
      stack,
      ErrorCode.platform,
    );

    return Result.err(
      ResultFailure(
        log.formatMessage(message),
      ),
    );
  } on Exception catch (e, stack) {
    final log = await _logError(e, e.toString(), stack, ErrorCode.exception);

    return Result.err(
      ResultFailure(
        log.formatMessage(e.toString()),
      ),
    );
  } catch (e, stack) {
    final log = await _logError(
      e,
      'Error desconocido (${e.runtimeType}): $e',
      stack,
      ErrorCode.unknown,
    );

    return Result.err(
      ResultFailure(
        log.formatMessage('Error desconocido (${e.runtimeType}): $e'),
      ),
    );
  }
}

Future<ErrorLogInfo> _logError(
  dynamic e,
  String message,
  StackTrace stack,
  ErrorCode errorCode,
) async {
  final errorId = _generateErrorId();

  final errorJson = {
    'errorId': errorId,
    'code': errorCode.code,
    'error': '$errorId - ${errorCode.code}: $message - $e',
    'type': e.runtimeType.toString(),
    'stack': stack.toString(),
    'timestamp': DateTime.now().toIso8601String(),
    'data': _extractData(e),
  };

  await AppLogStorageService.saveLog(
    message: jsonEncode(errorJson),
    level: LogLevel.error,
  );

  print(errorJson);

  return ErrorLogInfo(
    errorId: errorId,
    code: errorCode.code,
  );
}

dynamic _extractData(dynamic e) {
  try {
    // Caso 1: ResultException (ya tienes data 🔥)
    if (e is ResultException) {
      return _convertValue(e.data);
    }

    // Caso 2: si tiene propiedad "data"
    final dynamic data = (e as dynamic).data;
    return _convertValue(data);
  } catch (_) {}

  // Caso 3: si tiene "toJson"
  try {
    return e.toJson();
  } catch (_) {}

  return null;
}

dynamic _convertValue(dynamic value) {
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
