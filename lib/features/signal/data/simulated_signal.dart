import 'dart:async';

import 'package:field_visits/features/signal/domain/signal_repository.dart';

class SimulatedSignal implements SignalSimulator {
  final _changes = StreamController<bool>.broadcast();
  bool _hasSignal = true;

  @override
  bool get hasSignal => _hasSignal;

  @override
  Stream<bool> get changes => _changes.stream;

  @override
  void setSignal({required bool available}) {
    if (available == _hasSignal) return;
    _hasSignal = available;
    _changes.add(available);
  }
}
