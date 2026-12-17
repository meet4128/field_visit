import 'package:field_visits/features/visits/domain/entities/visit.dart';

/// Visits on the phone. Every method throws a `StorageFailure` if the phone's
/// storage fails.
abstract interface class VisitRepository {
  /// Fires after any visit is added or updated.
  Stream<void> get changes;

  /// Completes once the visit is safely stored.
  Future<void> add(Visit visit);

  Future<void> update(Visit visit);

  /// Visits logged on [day] in the phone's time zone, newest first.
  Future<List<Visit>> forDay(DateTime day);

  /// Everything not yet on the server, from any day, oldest first.
  Future<List<Visit>> unsynced();
}
