import 'package:equatable/equatable.dart';

sealed class TodayVisitsEvent extends Equatable {
  const TodayVisitsEvent();

  @override
  List<Object?> get props => [];
}

final class TodayVisitsRequested extends TodayVisitsEvent {
  const TodayVisitsRequested();
}
