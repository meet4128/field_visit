import 'package:field_visits/core/utils/clock.dart';
import 'package:field_visits/features/signal/data/simulated_signal.dart';
import 'package:field_visits/features/signal/domain/signal_repository.dart';
import 'package:field_visits/features/signal/presentation/bloc/signal_bloc.dart';
import 'package:field_visits/features/sync/data/fake_visit_uploader.dart';
import 'package:field_visits/features/sync/domain/repositories/visit_uploader.dart';
import 'package:field_visits/features/sync/domain/retry_policy.dart';
import 'package:field_visits/features/sync/domain/usecases/sync_visits.dart';
import 'package:field_visits/features/sync/presentation/bloc/sync_bloc.dart';
import 'package:field_visits/features/visits/data/datasources/visit_local_data_source.dart';
import 'package:field_visits/features/visits/data/repositories/visit_repository_impl.dart';
import 'package:field_visits/features/visits/domain/repositories/visit_repository.dart';
import 'package:field_visits/features/visits/domain/usecases/get_today_visits.dart';
import 'package:field_visits/features/visits/domain/usecases/log_visit.dart';
import 'package:field_visits/features/visits/presentation/log_visit/bloc/log_visit_bloc.dart';
import 'package:field_visits/features/visits/presentation/today/bloc/today_visits_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:uuid/uuid.dart';

final getIt = GetIt.instance;

/// The only place that knows which implementation stands behind an interface.
void configureDependencies() {
  getIt
    ..registerSingleton<Clock>(DateTime.now)
    // Signal
    ..registerLazySingleton<SignalSimulator>(SimulatedSignal.new)
    ..registerFactory(() => SignalBloc(getIt()))
    // Visits
    ..registerLazySingleton(VisitLocalDataSource.new)
    ..registerLazySingleton<VisitRepository>(
      () => VisitRepositoryImpl(getIt()),
    )
    ..registerFactory(() => GetTodayVisits(getIt(), getIt()))
    ..registerFactory(() => LogVisit(getIt(), getIt(), const Uuid().v4))
    ..registerFactory(
      () => TodayVisitsBloc(getTodayVisits: getIt(), visits: getIt()),
    )
    ..registerFactory(() => LogVisitBloc(logVisit: getIt()))
    // Sync
    ..registerSingleton(const RetryPolicy())
    ..registerLazySingleton<VisitUploader>(
      () => FakeVisitUploader(getIt<SignalSimulator>()),
    )
    ..registerFactory(() => SyncVisits(getIt(), getIt(), getIt(), getIt()))
    ..registerFactory(
      () => SyncBloc(
        syncVisits: getIt(),
        signal: getIt<SignalSimulator>(),
        policy: getIt(),
        clock: getIt(),
      ),
    );
}
