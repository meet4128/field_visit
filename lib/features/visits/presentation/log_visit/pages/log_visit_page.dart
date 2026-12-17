import 'package:field_visits/features/visits/presentation/log_visit/bloc/log_visit_bloc.dart';
import 'package:field_visits/features/visits/presentation/log_visit/bloc/log_visit_state.dart';
import 'package:field_visits/features/visits/presentation/log_visit/widgets/log_visit_form.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Pops with `true` once the visit is on the phone. If saving fails it stays
/// open, so what was typed is not lost.
class LogVisitPage extends StatelessWidget {
  const LogVisitPage({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocListener<LogVisitBloc, LogVisitState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: (context, state) {
          if (state.status == LogVisitStatus.saved) {
            Navigator.of(context).pop(true);
          } else if (state.status == LogVisitStatus.failed) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Could not save the visit. Try again.'),
              ),
            );
          }
        },
        child: Scaffold(
          appBar: AppBar(title: const Text('Log visit')),
          body: const LogVisitForm(),
        ),
      );
}
