import 'package:field_visits/app/home_page.dart';
import 'package:field_visits/app/injection.dart';
import 'package:field_visits/core/theme/app_theme.dart';
import 'package:field_visits/features/signal/presentation/bloc/signal_bloc.dart';
import 'package:field_visits/features/sync/presentation/bloc/sync_bloc.dart';
import 'package:field_visits/features/visits/presentation/log_visit/bloc/log_visit_bloc.dart';
import 'package:field_visits/features/visits/presentation/log_visit/pages/log_visit_page.dart';
import 'package:field_visits/features/visits/presentation/today/bloc/today_visits_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class FieldVisitsApp extends StatelessWidget {
  const FieldVisitsApp({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => getIt<SignalBloc>()),
          BlocProvider(create: (_) => getIt<SyncBloc>()),
          BlocProvider(create: (_) => getIt<TodayVisitsBloc>()),
        ],
        child: MaterialApp(
          title: 'Field Visits',
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          home: HomePage(
            logVisitPage: (_) => BlocProvider(
              create: (_) => getIt<LogVisitBloc>(),
              child: const LogVisitPage(),
            ),
          ),
        ),
      );
}
