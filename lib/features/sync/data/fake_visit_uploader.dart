import 'package:field_visits/core/error/failure.dart';
import 'package:field_visits/features/signal/domain/signal_repository.dart';
import 'package:field_visits/features/sync/domain/repositories/visit_uploader.dart';
import 'package:field_visits/features/visits/domain/entities/visit.dart';

/// Stands in for a real server, so the app runs with one command.
class FakeVisitUploader implements VisitUploader {
  const FakeVisitUploader(
    this._signal, {
    this.latency = const Duration(milliseconds: 800),
  });

  final SignalRepository _signal;
  final Duration latency;

  @override
  Future<void> upload(Visit visit) async {
    await Future<void>.delayed(latency);
    if (!_signal.hasSignal) throw const NoSignalFailure();
  }
}
