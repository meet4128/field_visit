import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:field_visits/core/error/failure.dart';
import 'package:field_visits/features/visits/domain/entities/today_visits.dart';
import 'package:field_visits/features/visits/domain/entities/visit_outcome.dart';
import 'package:field_visits/features/visits/domain/repositories/visit_repository.dart';
import 'package:field_visits/features/visits/domain/usecases/get_today_visits.dart';
import 'package:field_visits/features/visits/domain/usecases/log_visit.dart';
import 'package:field_visits/features/visits/presentation/log_visit/bloc/log_visit_bloc.dart';
import 'package:field_visits/features/visits/presentation/log_visit/bloc/log_visit_event.dart';
import 'package:field_visits/features/visits/presentation/log_visit/bloc/log_visit_state.dart';
import 'package:field_visits/features/visits/presentation/today/bloc/today_visits_bloc.dart';
import 'package:field_visits/features/visits/presentation/today/bloc/today_visits_event.dart';
import 'package:field_visits/features/visits/presentation/today/bloc/today_visits_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockVisits extends Mock implements VisitRepository {}

class _MockGetTodayVisits extends Mock implements GetTodayVisits {}

class _MockLogVisit extends Mock implements LogVisit {}

void main() {
  setUpAll(() => registerFallbackValue(VisitOutcome.orderPlaced));

  group('TodayVisitsBloc', () {
    const empty = TodayVisits(visits: []);
    const oneEarlier = TodayVisits(visits: [], earlierUnsynced: 1);
    late _MockVisits visits;
    late _MockGetTodayVisits getTodayVisits;
    late StreamController<void> changes;

    setUp(() {
      visits = _MockVisits();
      getTodayVisits = _MockGetTodayVisits();
      changes = StreamController<void>.broadcast();
      when(() => visits.changes).thenAnswer((_) => changes.stream);
    });
    tearDown(() => changes.close());

    TodayVisitsBloc build() =>
        TodayVisitsBloc(getTodayVisits: getTodayVisits, visits: visits);

    blocTest<TodayVisitsBloc, TodayVisitsState>(
      'reloads when a stored visit changes',
      setUp: () {
        final results = [empty, oneEarlier];
        when(getTodayVisits.call).thenAnswer((_) async => results.removeAt(0));
      },
      build: build,
      act: (bloc) async {
        bloc.add(const TodayVisitsRequested());
        await bloc.stream.first;
        changes.add(null);
      },
      expect: () => const [
        TodayVisitsLoaded(empty),
        TodayVisitsLoaded(oneEarlier),
      ],
    );

    blocTest<TodayVisitsBloc, TodayVisitsState>(
      'shows an error, then loads on retry',
      setUp: () {
        var calls = 0;
        when(getTodayVisits.call).thenAnswer((_) async {
          if (calls++ == 0) throw const StorageFailure();
          return empty;
        });
      },
      build: build,
      act: (bloc) async {
        bloc.add(const TodayVisitsRequested());
        await bloc.stream.first;
        bloc.add(const TodayVisitsRequested());
      },
      expect: () => const [
        TodayVisitsError(),
        TodayVisitsLoading(),
        TodayVisitsLoaded(empty),
      ],
    );
  });

  group('LogVisitBloc', () {
    const filled = LogVisitState(
      shopName: 'Corner Shop',
      outcome: VisitOutcome.followUp,
    );
    late _MockLogVisit logVisit;

    setUp(() => logVisit = _MockLogVisit());

    When<Future<void>> whenLogged() => when(
          () => logVisit(
            shopName: any(named: 'shopName'),
            outcome: any(named: 'outcome'),
            note: any(named: 'note'),
          ),
        );

    VerificationResult verifyLogged() => verify(
          () => logVisit(
            shopName: 'Corner Shop',
            outcome: VisitOutcome.followUp,
            note: '',
          ),
        );

    blocTest<LogVisitBloc, LogVisitState>(
      'does not save without a shop name and an outcome',
      build: () => LogVisitBloc(logVisit: logVisit),
      act: (bloc) => bloc
        ..add(const ShopNameChanged('   '))
        ..add(const LogVisitSubmitted()),
      skip: 1,
      expect: () => const [LogVisitState(shopName: '   ', showErrors: true)],
      verify: (_) => verifyZeroInteractions(logVisit),
    );

    blocTest<LogVisitBloc, LogVisitState>(
      'a double tap logs the visit once',
      setUp: () => whenLogged().thenAnswer((_) async {}),
      build: () => LogVisitBloc(logVisit: logVisit),
      seed: () => filled,
      act: (bloc) async {
        bloc
          ..add(const LogVisitSubmitted())
          ..add(const LogVisitSubmitted());
        await bloc.stream.firstWhere((s) => s.status == LogVisitStatus.saved);
        bloc.add(const LogVisitSubmitted());
      },
      expect: () => [
        filled.copyWith(status: LogVisitStatus.saving),
        filled.copyWith(status: LogVisitStatus.saved),
      ],
      verify: (_) => verifyLogged().called(1),
    );

    blocTest<LogVisitBloc, LogVisitState>(
      'keeps what was typed when saving fails',
      setUp: () => whenLogged().thenThrow(const StorageFailure()),
      build: () => LogVisitBloc(logVisit: logVisit),
      seed: () => filled,
      act: (bloc) => bloc.add(const LogVisitSubmitted()),
      expect: () => [
        filled.copyWith(status: LogVisitStatus.saving),
        filled.copyWith(status: LogVisitStatus.failed),
      ],
    );
  });
}
