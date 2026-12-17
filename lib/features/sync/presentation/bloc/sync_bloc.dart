import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:field_visits/core/error/failure.dart';
import 'package:field_visits/core/utils/clock.dart';
import 'package:field_visits/features/signal/domain/signal_repository.dart';
import 'package:field_visits/features/sync/domain/retry_policy.dart';
import 'package:field_visits/features/sync/domain/usecases/sync_visits.dart';
import 'package:field_visits/features/sync/presentation/bloc/sync_event.dart';
import 'package:field_visits/features/sync/presentation/bloc/sync_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Decides when to sync: on request, when a retry is due, and when the signal
/// returns. [SyncVisits] decides what to send.
class SyncBloc extends Bloc<SyncEvent, SyncState> {
  SyncBloc({
    required SyncVisits syncVisits,
    required SignalRepository signal,
    required RetryPolicy policy,
    required Clock clock,
  })  : _syncVisits = syncVisits,
        _policy = policy,
        _clock = clock,
        super(SyncState.idle) {
    // Sequential: two runs never overlap, so a visit is never sent twice at
    // once, and a request made during a run still gets its own run after it.
    on<SyncRequested>(_onRequested, transformer: sequential());
    _signalSubscription = signal.changes
        .where((hasSignal) => hasSignal)
        .listen((_) => add(const SyncRequested(force: true)));
  }

  final SyncVisits _syncVisits;
  final RetryPolicy _policy;
  final Clock _clock;
  late final StreamSubscription<bool> _signalSubscription;
  Timer? _retryTimer;
  bool _closing = false;

  Future<void> _onRequested(
    SyncRequested event,
    Emitter<SyncState> emit,
  ) async {
    _retryTimer?.cancel();
    emit(SyncState.syncing);
    DateTime? nextRun;
    try {
      nextRun = await _syncVisits(force: event.force);
    } on StorageFailure catch (e, stack) {
      addError(e, stack);
      nextRun = _clock().add(_policy.maxDelay);
    }
    emit(SyncState.idle);
    _scheduleRetry(nextRun);
  }

  void _scheduleRetry(DateTime? at) {
    if (at == null || _closing) return;
    final wait = at.difference(_clock());
    _retryTimer = Timer(
      wait.isNegative ? Duration.zero : wait,
      () => add(const SyncRequested()),
    );
  }

  @override
  Future<void> close() async {
    _closing = true;
    _retryTimer?.cancel();
    await _signalSubscription.cancel();
    return super.close();
  }
}
