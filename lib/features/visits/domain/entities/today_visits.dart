import 'package:equatable/equatable.dart';
import 'package:field_visits/features/visits/domain/entities/visit.dart';

class TodayVisits extends Equatable {
  const TodayVisits({required this.visits, this.earlierUnsynced = 0});

  /// Newest first.
  final List<Visit> visits;

  /// Unsynced visits from before today. They are not in [visits], so the
  /// screen mentions them separately rather than hiding them.
  final int earlierUnsynced;

  int get waiting =>
      earlierUnsynced +
      visits.where((v) => v.status != SyncStatus.synced).length;

  @override
  List<Object?> get props => [visits, earlierUnsynced];
}
