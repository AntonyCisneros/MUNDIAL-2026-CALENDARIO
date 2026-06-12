sealed class Failure {
  const Failure();
}

final class NetworkFailure extends Failure {
  const NetworkFailure();
}

final class TimeoutFailure extends Failure {
  const TimeoutFailure();
}

final class ServerFailure extends Failure {
  final int? statusCode;
  final String message;

  const ServerFailure({this.statusCode, required this.message});
}

final class UnknownFailure extends Failure {
  final String message;

  const UnknownFailure({required this.message});
}

final class ApiKeyFailure extends Failure {
  const ApiKeyFailure();
}
