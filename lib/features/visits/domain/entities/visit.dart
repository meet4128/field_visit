import 'package:equatable/equatable.dart';
import 'package:field_visits/features/visits/domain/entities/sync_problem.dart';
import 'package:field_visits/features/visits/domain/entities/visit_outcome.dart';

enum SyncStatus { pending, retrying, synced }

class Visit extends Equatable {
  const Visit({
    required this.id,
    required this.shopName,
    required this.outcome,
    required this.note,
    required this.createdAt,
    this.syncedAt,
    this.attempts = 0,
    this.nextAttemptAt,
    this.lastProblem,
  });

  /// Generated on the phone, so the server can recognise a repeated upload.
  final String id;
  final String shopName;
  final VisitOutcome outcome;
  final String note;
  final DateTime createdAt;

  final DateTime? syncedAt;

  /// Failed upload attempts so far.
  final int attempts;

  /// Null means "as soon as possible".
  final DateTime? nextAttemptAt;
  final SyncProblem? lastProblem;

  SyncStatus get status {
    if (syncedAt != null) return SyncStatus.synced;
    return attempts == 0 ? SyncStatus.pending : SyncStatus.retrying;
  }

  bool isDue(DateTime now) {
    final next = nextAttemptAt;
    return syncedAt == null && (next == null || !next.isAfter(now));
  }

  Visit markSynced(DateTime at) => _withSync(syncedAt: at, attempts: attempts);

  Visit markFailed(SyncProblem problem, {required DateTime nextAttemptAt}) =>
      _withSync(
        attempts: attempts + 1,
        nextAttemptAt: nextAttemptAt,
        lastProblem: problem,
      );

  Visit _withSync({
    required int attempts,
    DateTime? syncedAt,
    DateTime? nextAttemptAt,
    SyncProblem? lastProblem,
  }) =>
      Visit(
        id: id,
        shopName: shopName,
        outcome: outcome,
        note: note,
        createdAt: createdAt,
        syncedAt: syncedAt,
        attempts: attempts,
        nextAttemptAt: nextAttemptAt,
        lastProblem: lastProblem,
      );

  @override
  List<Object?> get props => [
        id,
        shopName,
        outcome,
        note,
        createdAt,
        syncedAt,
        attempts,
        nextAttemptAt,
        lastProblem,
      ];
}
