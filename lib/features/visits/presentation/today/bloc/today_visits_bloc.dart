import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:field_visits/core/error/failure.dart';
import 'package:field_visits/features/visits/domain/repositories/visit_repository.dart';
import 'package:field_visits/features/visits/domain/usecases/get_today_visits.dart';
import 'package:field_visits/features/visits/presentation/today/bloc/today_visits_event.dart';
import 'package:field_visits/features/visits/presentation/today/bloc/today_visits_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Today's list. Reloads whenever a stored visit changes.
class TodayVisitsBloc extends Bloc<TodayVisitsEvent, TodayVisitsState> {
  TodayVisitsBloc({
    required GetTodayVisits getTodayVisits,
    required VisitRepository visits,
  })  : _getTodayVisits = getTodayVisits,
        super(const TodayVisitsLoading()) {
    // Restartable: only the newest read matters.
    on<TodayVisitsRequested>(_onRequested, transformer: restartable());
    _subscription =
        visits.changes.listen((_) => add(const TodayVisitsRequested()));
  }

  final GetTodayVisits _getTodayVisits;
  late final StreamSubscription<void> _subscription;

  Future<void> _onRequested(
    TodayVisitsRequested event,
    Emitter<TodayVisitsState> emit,
  ) async {
    // A list already on screen stays there while it reloads.
    if (state is TodayVisitsError) emit(const TodayVisitsLoading());
    try {
      emit(TodayVisitsLoaded(await _getTodayVisits()));
    } on StorageFailure {
      emit(const TodayVisitsError());
    }
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
