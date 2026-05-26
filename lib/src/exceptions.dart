/// Exception thrown when request fails
class RequestException implements Exception {
  RequestException({this.message});

  final String? message;
}

/// Exception thrown when backend return errors
class ServerException implements Exception {}

/// Exception thrown when error occurs on client side
class InternalException implements Exception {}

/// Exception thrown when query fails
class DatabaseException implements Exception {
  DatabaseException([this.message = 'Error en la base de datos']);
  final String message;

  @override
  String toString() => message;
}

/// Exception thrown when No Element found
class NotFoundException implements Exception {}

/// Exception thrown when Invalid Resolution
class InvalidResolutionException implements Exception {}

/// Exception thrown when Invalid Resolution
class NoResolutionException implements Exception {
  const NoResolutionException(this.message);

  final String message;
}

/// Exception thrown when No Client Found
class NoClientException implements Exception {}

/// Exception thrown when request returns invalid
class ResultException implements Exception {
  const ResultException(this.message, {this.other = '', this.data});

  final String message;
  final String other;
  final dynamic data;
}

/// Exception thrown when No Client Found
class UnauthorizedException implements Exception {}

/// Exception thrown when No Internet Connection
class NoInternetException implements Exception {}

class DatabaseNoResult implements Exception {}

enum ResultExceptionType { noShift }

class ResultExceptionCustom implements Exception {
  const ResultExceptionCustom(this.message);

  final String message;
}

class ResultNotFoundException implements Exception {
  const ResultNotFoundException([this.message = 'Información no encontrada']);
  final String message;

  @override
  String toString() => 'ResultNotFoundException: $message';
}

//new

/// Excepción lanzada cuando falla una solicitud de red
class NetworkRequestException implements Exception {}

/// Excepción lanzada cuando el servidor devuelve un error inesperado
class ServerResponseException implements Exception {}

/// Excepción lanzada cuando ocurre un error en la base de datos
class DatabaseErrorException implements Exception {}

/// Excepción lanzada cuando no se encuentran datos en la base de datos
class DataNotFoundException implements Exception {}

/// Excepción lanzada cuando se intenta acceder sin permisos válidos
class UnauthorizedAccessException implements Exception {}

/// Excepción lanzada cuando no hay conexión a Internet
class NoInternetConnectionException implements Exception {}

/// Excepción lanzada cuando los datos recibidos son nulos o inválidos
class InvalidDataException implements Exception {
  const InvalidDataException(this.message);
  final String message;
}

/// Excepción lanzada cuando la operación falla por una configuración incorrecta
class ConfigurationException implements Exception {
  const ConfigurationException(this.message);
  final String message;
}

/// Excepción lanzada cuando ocurre un error desconocido en la aplicación
class UnknownApplicationException implements Exception {
  const UnknownApplicationException([
    this.message = 'Error desconocido en la aplicación',
  ]);
  final String message;

  @override
  String toString() => 'UnknownApplicationException: $message';
}

class NoBDConnectedException implements Exception {
  const NoBDConnectedException([
    this.message = 'No hay conexión a la base de datos',
  ]);
  final String message;

  @override
  String toString() => 'NoBDConnectedException: $message';
}

// error de sintaxis sql
class SqlSyntaxErrorException implements Exception {
  const SqlSyntaxErrorException([
    this.message = 'Error de sintaxis SQL',
  ]);
  final String message;

  @override
  String toString() => 'SqlSyntaxErrorException: $message';
}

class SqlException implements Exception {
  SqlException({
    required this.message,
    required this.sql,
    required this.error,
    required this.stack,
  });
  final String message;
  final String sql;
  final dynamic error;
  final StackTrace stack;

  @override
  String toString() {
    return 'SqlException: $message - SQL: $sql - Error: $error';
  }
}
