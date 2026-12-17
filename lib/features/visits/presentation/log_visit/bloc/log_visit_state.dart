import 'package:equatable/equatable.dart';
import 'package:field_visits/features/visits/domain/entities/visit_outcome.dart';

enum LogVisitStatus { editing, saving, saved, failed }

final class LogVisitState extends Equatable {
  const LogVisitState({
    this.shopName = '',
    this.outcome,
    this.note = '',
    this.status = LogVisitStatus.editing,
    this.showErrors = false,
  });

  final String shopName;
  final VisitOutcome? outcome;
  final String note;
  final LogVisitStatus status;

  /// True once a save was tried with something missing.
  final bool showErrors;

  bool get hasShopName => shopName.trim().isNotEmpty;
  bool get isValid => hasShopName && outcome != null;

  LogVisitState copyWith({
    String? shopName,
    VisitOutcome? outcome,
    String? note,
    LogVisitStatus? status,
    bool? showErrors,
  }) =>
      LogVisitState(
        shopName: shopName ?? this.shopName,
        outcome: outcome ?? this.outcome,
        note: note ?? this.note,
        status: status ?? this.status,
        showErrors: showErrors ?? this.showErrors,
      );

  @override
  List<Object?> get props => [shopName, outcome, note, status, showErrors];
}
