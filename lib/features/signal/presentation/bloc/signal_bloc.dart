import 'dart:async';

import 'package:field_visits/features/signal/domain/signal_repository.dart';
import 'package:field_visits/features/signal/presentation/bloc/signal_event.dart';
import 'package:field_visits/features/signal/presentation/bloc/signal_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Whether there is signal, and the switch that simulates losing it. Toggling
/// drives the repository; the state only follows what the repository reports,
/// so it stays the single source of truth.
class SignalBloc extends Bloc<SignalEvent, SignalState> {
  SignalBloc(this._signal) : super(SignalState(hasSignal: _signal.hasSignal)) {
    on<SignalToggled>(_onToggled);
    on<SignalChanged>(_onChanged);
    _subscription = _signal.changes
        .listen((hasSignal) => add(SignalChanged(hasSignal: hasSignal)));
  }

  final SignalSimulator _signal;
  late final StreamSubscription<bool> _subscription;

  void _onToggled(SignalToggled event, Emitter<SignalState> emit) =>
      _signal.setSignal(available: event.available);

  void _onChanged(SignalChanged event, Emitter<SignalState> emit) =>
      emit(SignalState(hasSignal: event.hasSignal));

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
