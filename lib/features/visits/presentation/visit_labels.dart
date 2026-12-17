import 'package:field_visits/features/visits/domain/entities/sync_problem.dart';
import 'package:field_visits/features/visits/domain/entities/visit_outcome.dart';

extension VisitOutcomeLabel on VisitOutcome {
  String get label => switch (this) {
        VisitOutcome.orderPlaced => 'Order placed',
        VisitOutcome.followUp => 'Follow up',
        VisitOutcome.notInterested => 'Not interested',
        VisitOutcome.shopClosed => 'Shop closed',
      };
}

extension SyncProblemLabel on SyncProblem {
  String get label => switch (this) {
        SyncProblem.noSignal => 'No signal',
        SyncProblem.timedOut => 'Timed out',
        SyncProblem.other => 'Upload failed',
      };
}
