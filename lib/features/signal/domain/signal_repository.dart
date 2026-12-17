/// Whether the phone can reach the network.
abstract interface class SignalRepository {
  bool get hasSignal;

  /// Fires only when the value changes.
  Stream<bool> get changes;
}

/// Lets a person lose the signal on purpose. A production app would not bind
/// this, only a [SignalRepository] backed by the OS.
abstract interface class SignalSimulator implements SignalRepository {
  void setSignal({required bool available});
}
