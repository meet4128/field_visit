import 'package:field_visits/core/theme/app_spacing.dart';
import 'package:field_visits/core/widgets/app_loading_view.dart';
import 'package:field_visits/core/widgets/app_message_view.dart';
import 'package:field_visits/features/visits/presentation/today/bloc/today_visits_bloc.dart';
import 'package:field_visits/features/visits/presentation/today/bloc/today_visits_event.dart';
import 'package:field_visits/features/visits/presentation/today/bloc/today_visits_state.dart';
import 'package:field_visits/features/visits/presentation/today/widgets/visit_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Today's list in each of its states: loading, error, empty and loaded.
class TodayVisitsView extends StatelessWidget {
  const TodayVisitsView({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<TodayVisitsBloc>().state;
    return switch (state) {
      TodayVisitsLoading() => const AppLoadingView(),
      TodayVisitsError() => AppMessageView(
          icon: Icons.error_outline,
          message: "Could not load today's visits",
          onAction: () =>
              context.read<TodayVisitsBloc>().add(const TodayVisitsRequested()),
        ),
      TodayVisitsLoaded(:final today) when today.visits.isEmpty =>
        const AppMessageView(
          icon: Icons.storefront_outlined,
          message: 'No visits logged today',
        ),
      TodayVisitsLoaded(:final today) => ListView.builder(
          padding: const EdgeInsets.only(bottom: AppSpacing.belowFab),
          itemCount: today.visits.length,
          itemBuilder: (_, i) => VisitTile(visit: today.visits[i]),
        ),
    };
  }
}
