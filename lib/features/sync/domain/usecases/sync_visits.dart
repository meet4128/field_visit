import 'dart:async';

import 'package:field_visits/core/error/failure.dart';
import 'package:field_visits/core/utils/clock.dart';
import 'package:field_visits/features/sync/domain/repositories/visit_uploader.dart';
import 'package:field_visits/features/sync/domain/retry_policy.dart';
import 'package:field_visits/features/visits/domain/entities/sync_problem.dart';
import 'package:field_visits/features/visits/domain/entities/visit.dart';
import 'package:field_visits/features/visits/domain/repositories/visit_repository.dart';

/// Uploads every unsynced visit that is due, one at a time, and records the
/// result on the phone. One failure does not stop the others.
class SyncVisits {
  const SyncVisits(this._visits, this._uploader, this._policy, this._clock);

  final VisitRepository _visits;
  final VisitUploader _uploader;
  final RetryPolicy _policy;
  final Clock _clock;

  /// With [force], ignores the backoff wait. Returns when to run next, or null
  /// if everything is synced.
  Future<DateTime?> call({bool force = false}) async {
    for (final visit in await _visits.unsynced()) {
      if (force || visit.isDue(_clock())) {
        await _visits.update(await _upload(visit));
      }
    }
    return _nextRun();
  }

  Future<Visit> _upload(Visit visit) async {
    try {
      await _uploader.upload(visit).timeout(_policy.uploadTimeout);
      return visit.markSynced(_clock());
    } on TimeoutException {
      return _failed(visit, SyncProblem.timedOut);
    } on NoSignalFailure {
      return _failed(visit, SyncProblem.noSignal);
    } catch (_) {
      return _failed(visit, SyncProblem.other);
    }
  }

  Visit _failed(Visit visit, SyncProblem problem) => visit.markFailed(
        problem,
        nextAttemptAt: _clock().add(_policy.delayAfter(visit.attempts + 1)),
      );

  /// Reads the table again, so a visit saved during this run is picked up.
  Future<DateTime?> _nextRun() async {
    final waiting = await _visits.unsynced();
    if (waiting.isEmpty) return null;
    final now = _clock();
    return waiting
        .map((v) => v.nextAttemptAt ?? now)
        .reduce((a, b) => a.isBefore(b) ? a : b);
  }
}
