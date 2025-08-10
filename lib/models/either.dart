class Either<Failure, Success> {
  final Failure? _failure;
  final Success? _success;
  final bool isFailure;

  Either._(this._failure, this._success, this.isFailure);

  factory Either.failure(Failure failure) {
    return Either._(failure, null, true);
  }

  factory Either.success(Success value) {
    return Either._(null, value, false);
  }

  T when<T>(T Function(Failure) failure, T Function(Success) success) {
    if (isFailure) {
      return failure(this._failure as Failure);
    } else {
      return success(this._success as Success);
    }
  }
}
