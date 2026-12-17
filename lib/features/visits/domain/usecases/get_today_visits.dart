import 'package:field_visits/core/utils/clock.dart';
import 'package:field_visits/features/visits/domain/entities/today_visits.dart';
import 'package:field_visits/features/visits/domain/repositories/visit_repository.dart';

class GetTodayVisits {
  const GetTodayVisits(this._visits, this._clock);

  final VisitRepository _visits;
  final Clock _clock;

  Future<TodayVisits> call() async {
    final now = _clock();
    final startOfToday = DateTime(now.year, now.month, now.day);
    final today = await _visits.forDay(now);
    final unsynced = await _visits.unsynced();
    return TodayVisits(
      visits: today,
      earlierUnsynced:
          unsynced.where((v) => v.createdAt.isBefore(startOfToday)).length,
    );
  }
}
