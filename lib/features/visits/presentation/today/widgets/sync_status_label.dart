import 'package:field_visits/core/widgets/icon_label.dart';
import 'package:field_visits/features/visits/domain/entities/sync_problem.dart';
import 'package:field_visits/features/visits/domain/entities/visit.dart';
import 'package:field_visits/features/visits/presentation/visit_labels.dart';
import 'package:flutter/material.dart';

class SyncStatusLabel extends StatelessWidget {
  const SyncStatusLabel({super.key, required this.status, this.problem});

  final SyncStatus status;
  final SyncProblem? problem;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return switch (status) {
      SyncStatus.synced => IconLabel(
          icon: Icons.cloud_done,
          label: 'Synced',
          color: colors.primary,
        ),
      SyncStatus.pending => IconLabel(
          icon: Icons.schedule,
          label: 'Pending',
          color: colors.outline,
        ),
      SyncStatus.retrying => IconLabel(
          icon: Icons.sync_problem,
          label: '${(problem ?? SyncProblem.other).label}, will retry',
          color: colors.error,
        ),
    };
  }
}
