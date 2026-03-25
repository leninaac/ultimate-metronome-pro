/// Hierarquia de falhas de domínio.
/// Preferir retornar Failure em vez de lançar exceções não tratadas.
sealed class Failure {
  const Failure(this.message);
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

class MetronomeFailure extends Failure {
  const MetronomeFailure(super.message);
}

class TimerFailure extends Failure {
  const TimerFailure(super.message);
}

class StorageFailure extends Failure {
  const StorageFailure(super.message);
}
