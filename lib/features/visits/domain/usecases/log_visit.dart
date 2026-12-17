import 'package:field_visits/core/utils/clock.dart';
import 'package:field_visits/features/visits/domain/entities/visit.dart';
import 'package:field_visits/features/visits/domain/entities/visit_outcome.dart';
import 'package:field_visits/features/visits/domain/repositories/visit_repository.dart';

typedef IdGenerator = String Function();

/// Saves a visit on the phone. Uploading it is a separate concern.
class LogVisit {
  const LogVisit(this._visits, this._clock, this._newId);

  final VisitRepository _visits;
  final Clock _clock;
  final IdGenerator _newId;

  Future<void> call({
    required String shopName,
    required VisitOutcome outcome,
    required String note,
  }) =>
      _visits.add(Visit(
        id: _newId(),
        shopName: shopName.trim(),
        outcome: outcome,
        note: note.trim(),
        createdAt: _clock(),
      ));
}
