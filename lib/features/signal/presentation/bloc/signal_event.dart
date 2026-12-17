import 'package:equatable/equatable.dart';

sealed class SignalEvent extends Equatable {
  const SignalEvent();

  @override
  List<Object?> get props => [];
}

/// The person flipped the simulated-signal switch.
final class SignalToggled extends SignalEvent {
  const SignalToggled({required this.available});

  final bool available;

  @override
  List<Object?> get props => [available];
}

/// The repository reported a new signal value.
final class SignalChanged extends SignalEvent {
  const SignalChanged({required this.hasSignal});

  final bool hasSignal;

  @override
  List<Object?> get props => [hasSignal];
}
