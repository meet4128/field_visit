import 'package:bloc_test/bloc_test.dart';
import 'package:field_visits/app/home_page.dart';
import 'package:field_visits/features/signal/presentation/bloc/signal_bloc.dart';
import 'package:field_visits/features/signal/presentation/bloc/signal_event.dart';
import 'package:field_visits/features/signal/presentation/bloc/signal_state.dart';
import 'package:field_visits/features/sync/presentation/bloc/sync_bloc.dart';
import 'package:field_visits/features/sync/presentation/bloc/sync_event.dart';
import 'package:field_visits/features/sync/presentation/bloc/sync_state.dart';
import 'package:field_visits/features/visits/domain/entities/sync_problem.dart';
import 'package:field_visits/features/visits/domain/entities/today_visits.dart';
import 'package:field_visits/features/visits/domain/entities/visit.dart';
import 'package:field_visits/features/visits/domain/entities/visit_outcome.dart';
import 'package:field_visits/features/visits/domain/usecases/log_visit.dart';
import 'package:field_visits/features/visits/presentation/log_visit/bloc/log_visit_bloc.dart';
import 'package:field_visits/features/visits/presentation/log_visit/pages/log_visit_page.dart';
import 'package:field_visits/features/visits/presentation/today/bloc/today_visits_bloc.dart';
import 'package:field_visits/features/visits/presentation/today/bloc/today_visits_event.dart';
import 'package:field_visits/features/visits/presentation/today/bloc/today_visits_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSignalBloc extends MockBloc<SignalEvent, SignalState>
    implements SignalBloc {}

class _MockSyncBloc extends MockBloc<SyncEvent, SyncState>
    implements SyncBloc {}

class _MockTodayVisitsBloc extends MockBloc<TodayVisitsEvent, TodayVisitsState>
    implements TodayVisitsBloc {}

class _MockLogVisit extends Mock implements LogVisit {}

void main() {
  late _MockSignalBloc signal;
  late _MockSyncBloc sync;
  late _MockTodayVisitsBloc today;
  late _MockLogVisit logVisit;

  setUpAll(() => registerFallbackValue(VisitOutcome.orderPlaced));

  setUp(() {
    signal = _MockSignalBloc();
    sync = _MockSyncBloc();
    today = _MockTodayVisitsBloc();
    logVisit = _MockLogVisit();
    when(() => signal.state).thenReturn(const SignalState(hasSignal: true));
    when(() => sync.state).thenReturn(SyncState.idle);
    when(() => sync.isClosed).thenReturn(false);
  });

  Future<void> pumpHome(WidgetTester tester, TodayVisitsState state) async {
    when(() => today.state).thenReturn(state);
    await tester.pumpWidget(MultiBlocProvider(
      providers: [
        BlocProvider<SignalBloc>.value(value: signal),
        BlocProvider<SyncBloc>.value(value: sync),
        BlocProvider<TodayVisitsBloc>.value(value: today),
      ],
      child: MaterialApp(
        home: HomePage(
          logVisitPage: (_) => BlocProvider(
            create: (_) => LogVisitBloc(logVisit: logVisit),
            child: const LogVisitPage(),
          ),
        ),
      ),
    ));
    clearInteractions(today);
    clearInteractions(sync);
  }

  testWidgets('loading', (tester) async {
    await pumpHome(tester, const TodayVisitsLoading());
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('empty', (tester) async {
    await pumpHome(
      tester,
      const TodayVisitsLoaded(TodayVisits(visits: [])),
    );
    expect(find.text('No visits logged today'), findsOneWidget);
    expect(find.text('Sync now'), findsNothing);
  });

  testWidgets('error, with a retry', (tester) async {
    await pumpHome(tester, const TodayVisitsError());
    await tester.tap(find.text('Try again'));
    verify(() => today.add(const TodayVisitsRequested())).called(1);
  });

  testWidgets('each visit shows its sync status, and sync can be forced',
      (tester) async {
    final time = DateTime(2026, 1, 15, 12);
    Visit visit(String name) => Visit(
          id: name,
          shopName: name,
          outcome: VisitOutcome.orderPlaced,
          note: '',
          createdAt: time,
        );
    await pumpHome(
      tester,
      TodayVisitsLoaded(TodayVisits(
        visits: [
          visit('new'),
          visit('sent').markSynced(time),
          visit('failed').markFailed(SyncProblem.noSignal, nextAttemptAt: time),
        ],
        earlierUnsynced: 1,
      )),
    );

    expect(find.text('Pending'), findsOneWidget);
    expect(find.text('Synced'), findsOneWidget);
    expect(find.text('No signal, will retry'), findsOneWidget);
    expect(find.text('3 waiting to sync'), findsOneWidget);

    await tester.tap(find.text('Sync now'));
    verify(() => sync.add(const SyncRequested(force: true))).called(1);
  });

  testWidgets('logging a visit checks the form, saves, then asks for a sync',
      (tester) async {
    when(
      () => logVisit(
        shopName: any(named: 'shopName'),
        outcome: any(named: 'outcome'),
        note: any(named: 'note'),
      ),
    ).thenAnswer((_) async {});
    await pumpHome(
      tester,
      const TodayVisitsLoaded(TodayVisits(visits: [])),
    );
    await tester.tap(find.text('Log visit'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save visit'));
    await tester.pumpAndSettle();
    expect(find.text('Enter the shop name'), findsOneWidget);
    expect(find.text('Pick an outcome'), findsOneWidget);
    verifyNever(() => sync.add(const SyncRequested()));

    await tester.enterText(find.byType(TextField).first, 'Corner Shop');
    await tester.tap(find.text('Follow up'));
    await tester.pump();
    await tester.tap(find.text('Save visit'));
    await tester.pumpAndSettle();

    expect(find.text("Today's visits"), findsOneWidget);
    verify(
      () => logVisit(
        shopName: 'Corner Shop',
        outcome: VisitOutcome.followUp,
        note: '',
      ),
    ).called(1);
    verify(() => sync.add(const SyncRequested())).called(1);
  });
}
