import 'package:equatable/equatable.dart';
import 'package:field_visits/features/visits/domain/entities/visit_outcome.dart';

sealed class LogVisitEvent extends Equatable {
  const LogVisitEvent();

  @override
  List<Object?> get props => [];
}

final class ShopNameChanged extends LogVisitEvent {
  const ShopNameChanged(this.shopName);

  final String shopName;

  @override
  List<Object?> get props => [shopName];
}

final class OutcomeSelected extends LogVisitEvent {
  const OutcomeSelected(this.outcome);

  final VisitOutcome outcome;

  @override
  List<Object?> get props => [outcome];
}

final class NoteChanged extends LogVisitEvent {
  const NoteChanged(this.note);

  final String note;

  @override
  List<Object?> get props => [note];
}

final class LogVisitSubmitted extends LogVisitEvent {
  const LogVisitSubmitted();
}
