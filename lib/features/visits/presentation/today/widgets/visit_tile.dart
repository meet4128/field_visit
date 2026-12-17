import 'package:field_visits/core/theme/app_spacing.dart';
import 'package:field_visits/features/visits/domain/entities/visit.dart';
import 'package:field_visits/features/visits/presentation/today/widgets/sync_status_label.dart';
import 'package:field_visits/features/visits/presentation/visit_labels.dart';
import 'package:flutter/material.dart';

class VisitTile extends StatelessWidget {
  const VisitTile({super.key, required this.visit});

  final Visit visit;

  @override
  Widget build(BuildContext context) {
    final time = TimeOfDay.fromDateTime(visit.createdAt).format(context);
    return ListTile(
      title: Text(visit.shopName),
      isThreeLine: true,
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${visit.outcome.label} · $time'),
          if (visit.note.isNotEmpty)
            Text(visit.note, maxLines: 2, overflow: TextOverflow.ellipsis),
          const SizedBox(height: AppSpacing.xs),
          SyncStatusLabel(status: visit.status, problem: visit.lastProblem),
        ],
      ),
    );
  }
}
