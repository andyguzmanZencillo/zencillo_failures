import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  const Failure();

  @override
  List<Object?> get props => [];
}

class RequestFailure extends Failure {
  const RequestFailure({this.erroMessage, this.other = ''});

  final String? erroMessage;
  final String other;
}

class SocketFailure extends Failure {
  const SocketFailure({this.erroMessage, this.other = ''});

  final String? erroMessage;
  final String other;
}

class DatabaseFailure extends Failure {}

class NotFoundFailure extends Failure {}

class InvalidResolutionFailure extends Failure {}

class NoResolutionFailure extends Failure {
  const NoResolutionFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class NoClientFailure extends Failure {}

class ResultFailure extends Failure {
  const ResultFailure(this.message, {this.other = '', this.data});

  final String message;
  final String other;
  @override
  final dynamic data;

  @override
  List<Object?> get props => [message, other, data];
}

class ResultFailureCustomends extends Failure {
  const ResultFailureCustomends(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class ResultFailureCustom extends Failure {
  const ResultFailureCustom(
    this.message,
  );

  final String message;

  @override
  List<Object?> get props => [message];
}

class ConnectionFailure extends Failure {}

class UnauthorizedFailure extends Failure {}

class NoInternetFailure extends Failure {}

class DatabaseNoResultFailure extends Failure {}
