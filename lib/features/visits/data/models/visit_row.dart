import 'package:field_visits/features/visits/domain/entities/sync_problem.dart';
import 'package:field_visits/features/visits/domain/entities/visit.dart';
import 'package:field_visits/features/visits/domain/entities/visit_outcome.dart';

/// Maps a [Visit] to and from a row of the `visits` table.
abstract final class VisitRow {
  static Map<String, Object?> fromEntity(Visit visit) => {
        'id': visit.id,
        'shop_name': visit.shopName,
        'outcome': visit.outcome.name,
        'note': visit.note,
        'created_at': visit.createdAt.millisecondsSinceEpoch,
        'synced_at': visit.syncedAt?.millisecondsSinceEpoch,
        'attempts': visit.attempts,
        'next_attempt_at': visit.nextAttemptAt?.millisecondsSinceEpoch,
        'last_error': visit.lastProblem?.name,
      };

  static Visit toEntity(Map<String, Object?> row) => Visit(
        id: row['id']! as String,
        shopName: row['shop_name']! as String,
        outcome: VisitOutcome.values.byName(row['outcome']! as String),
        note: row['note']! as String,
        createdAt: _date(row['created_at'])!,
        syncedAt: _date(row['synced_at']),
        attempts: row['attempts']! as int,
        nextAttemptAt: _date(row['next_attempt_at']),
        lastProblem: _problem(row['last_error'] as String?),
      );

  static DateTime? _date(Object? millis) => millis == null
      ? null
      : DateTime.fromMillisecondsSinceEpoch(millis as int);

  static SyncProblem? _problem(String? name) => name == null
      ? null
      : SyncProblem.values.asNameMap()[name] ?? SyncProblem.other;
}
