import 'package:failures/failures.dart';

class FailureGeneric {
  static String getCode({
    required Failure failure,
  }) {
    if (failure is SocketFailure) {
      return '';
    } else if (failure is ResultFailure) {
      return failure.other;
    } else if (failure is ResultFailureCustom) {
      return '';
    } else if (failure is RequestFailure) {
      return '';
    } else {
      return '';
    }
  }

  static dynamic getData({
    required Failure failure,
  }) {
    if (failure is SocketFailure) {
      return '';
    } else if (failure is ResultFailure) {
      return failure.data;
    } else if (failure is ResultFailureCustom) {
      return '';
    } else if (failure is RequestFailure) {
      return '';
    } else {
      return '';
    }
  }

  static String message({
    required Failure failure,
    String messageSocket = 'Error de conexión',
    required String messageResult,
  }) {
    if (failure is SocketFailure) {
      return 'Error de conexión: ${failure.erroMessage}';
    } else if (failure is ResultFailure) {
      return failure.message;
    } else if (failure is ResultFailureCustom) {
      return failure.message;
    } else if (failure is RequestFailure) {
      return failure.erroMessage ?? messageSocket;
    } else {
      return messageResult;
    }
  }
}
