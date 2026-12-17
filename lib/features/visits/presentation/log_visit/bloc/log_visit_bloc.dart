import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:field_visits/core/error/failure.dart';
import 'package:field_visits/features/visits/domain/usecases/log_visit.dart';
import 'package:field_visits/features/visits/presentation/log_visit/bloc/log_visit_event.dart';
import 'package:field_visits/features/visits/presentation/log_visit/bloc/log_visit_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LogVisitBloc extends Bloc<LogVisitEvent, LogVisitState> {
  LogVisitBloc({required LogVisit logVisit})
      : _logVisit = logVisit,
        super(const LogVisitState()) {
    on<ShopNameChanged>(
      (event, emit) => emit(state.copyWith(shopName: event.shopName)),
    );
    on<OutcomeSelected>(
      (event, emit) => emit(state.copyWith(outcome: event.outcome)),
    );
    on<NoteChanged>((event, emit) => emit(state.copyWith(note: event.note)));
    // Droppable: a second tap while saving must not log the visit twice.
    on<LogVisitSubmitted>(_onSubmitted, transformer: droppable());
  }

  final LogVisit _logVisit;

  Future<void> _onSubmitted(
    LogVisitSubmitted event,
    Emitter<LogVisitState> emit,
  ) async {
    if (state.status == LogVisitStatus.saved) return;
    final outcome = state.outcome;
    if (!state.isValid || outcome == null) {
      emit(state.copyWith(showErrors: true));
      return;
    }
    emit(state.copyWith(status: LogVisitStatus.saving));
    try {
      await _logVisit(
        shopName: state.shopName,
        outcome: outcome,
        note: state.note,
      );
      emit(state.copyWith(status: LogVisitStatus.saved));
    } on StorageFailure {
      emit(state.copyWith(status: LogVisitStatus.failed));
    }
  }
}
