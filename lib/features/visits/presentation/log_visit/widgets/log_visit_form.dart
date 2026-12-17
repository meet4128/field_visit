import 'package:field_visits/core/theme/app_spacing.dart';
import 'package:field_visits/core/widgets/app_choice_field.dart';
import 'package:field_visits/core/widgets/app_primary_button.dart';
import 'package:field_visits/core/widgets/app_text_field.dart';
import 'package:field_visits/features/visits/domain/entities/visit_outcome.dart';
import 'package:field_visits/features/visits/presentation/log_visit/bloc/log_visit_bloc.dart';
import 'package:field_visits/features/visits/presentation/log_visit/bloc/log_visit_event.dart';
import 'package:field_visits/features/visits/presentation/log_visit/bloc/log_visit_state.dart';
import 'package:field_visits/features/visits/presentation/visit_labels.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LogVisitForm extends StatelessWidget {
  const LogVisitForm({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<LogVisitBloc>();
    final state = context.watch<LogVisitBloc>().state;
    final isSaving = state.status == LogVisitStatus.saving;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        AppTextField(
          label: 'Shop name',
          enabled: !isSaving,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          errorText: state.showErrors && !state.hasShopName
              ? 'Enter the shop name'
              : null,
          onChanged: (value) => bloc.add(ShopNameChanged(value)),
        ),
        const SizedBox(height: AppSpacing.md),
        AppChoiceField<VisitOutcome>(
          label: 'Outcome',
          enabled: !isSaving,
          options: VisitOutcome.values,
          labelOf: (outcome) => outcome.label,
          selected: state.outcome,
          errorText: state.showErrors && state.outcome == null
              ? 'Pick an outcome'
              : null,
          onSelected: (outcome) => bloc.add(OutcomeSelected(outcome)),
        ),
        const SizedBox(height: AppSpacing.md),
        AppTextField(
          label: 'Note (optional)',
          enabled: !isSaving,
          maxLines: 4,
          onChanged: (value) => bloc.add(NoteChanged(value)),
        ),
        const SizedBox(height: AppSpacing.lg),
        AppPrimaryButton(
          label: 'Save visit',
          isBusy: isSaving,
          onPressed: () => bloc.add(const LogVisitSubmitted()),
        ),
      ],
    );
  }
}
