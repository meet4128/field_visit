/// What the data layer throws. Nothing above it sees a plugin exception.
sealed class Failure implements Exception {
  const Failure();
}

class StorageFailure extends Failure {
  const StorageFailure([this.cause]);

  final Object? cause;

  @override
  String toString() => 'StorageFailure($cause)';
}

class NoSignalFailure extends Failure {
  const NoSignalFailure();
}
