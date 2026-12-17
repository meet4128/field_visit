import 'package:equatable/equatable.dart';
import 'package:field_visits/features/visits/domain/entities/today_visits.dart';

sealed class TodayVisitsState extends Equatable {
  const TodayVisitsState();

  @override
  List<Object?> get props => [];
}

final class TodayVisitsLoading extends TodayVisitsState {
  const TodayVisitsLoading();
}

final class TodayVisitsLoaded extends TodayVisitsState {
  const TodayVisitsLoaded(this.today);

  final TodayVisits today;

  @override
  List<Object?> get props => [today];
}

final class TodayVisitsError extends TodayVisitsState {
  const TodayVisitsError();
}
