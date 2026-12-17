import 'dart:async';

import 'package:field_visits/core/error/failure.dart';
import 'package:field_visits/features/signal/data/simulated_signal.dart';
import 'package:field_visits/features/sync/data/fake_visit_uploader.dart';
import 'package:field_visits/features/sync/domain/repositories/visit_uploader.dart';
import 'package:field_visits/features/sync/domain/retry_policy.dart';
import 'package:field_visits/features/sync/domain/usecases/sync_visits.dart';
import 'package:field_visits/features/sync/presentation/bloc/sync_bloc.dart';
import 'package:field_visits/features/sync/presentation/bloc/sync_event.dart';
import 'package:field_visits/features/sync/presentation/bloc/sync_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_phone.dart';
import '../../helpers/test_server.dart';

void main() {
  late TestPhone phone;
  late SimulatedSignal signal;
  late SyncBloc bloc;

  void startBloc(VisitUploader uploader, RetryPolicy policy) => bloc = SyncBloc(
        syncVisits: SyncVisits(phone.visits, uploader, policy, DateTime.now),
        signal: signal,
        policy: policy,
        clock: DateTime.now,
      );

  Future<void> everythingSynced() async {
    while ((await phone.visits.unsynced()).isNotEmpty) {
      await phone.visits.changes.first.timeout(const Duration(seconds: 5));
    }
  }

  setUp(() async {
    phone = await TestPhone.start();
    signal = SimulatedSignal();
  });
  tearDown(() async {
    await bloc.close();
    await phone.dispose();
  });

  test('retries on its own until the upload succeeds', () async {
    final server = TestServer();
    server.onRequest = (_) async {
      if (server.calls < 3) throw const NoSignalFailure();
    };
    startBloc(
      server,
      const RetryPolicy(baseDelay: Duration(milliseconds: 10)),
    );
    await phone.visits.add(phone.visit('a'));

    bloc.add(const SyncRequested());
    await everythingSynced();

    expect(server.calls, 3);
  });

  test('syncs as soon as the signal returns, without waiting for the backoff',
      () async {
    startBloc(
      FakeVisitUploader(signal, latency: Duration.zero),
      const RetryPolicy(baseDelay: Duration(minutes: 1)),
    );
    signal.setSignal(available: false);
    await phone.visits.add(phone.visit('a'));
    bloc.add(const SyncRequested());
    await bloc.stream.firstWhere((s) => s == SyncState.idle);
    expect(await phone.visits.unsynced(), hasLength(1));

    signal.setSignal(available: true);
    await everythingSynced();
  });

  test(
      'a visit saved while a sync is running is sent once, and not in parallel',
      () async {
    final server = TestServer();
    final started = Completer<void>();
    final release = Completer<void>();
    var active = 0;
    var mostActive = 0;
    server.onRequest = (visit) async {
      active++;
      if (active > mostActive) mostActive = active;
      if (visit.id == 'a') {
        started.complete();
        await release.future;
      }
      active--;
    };
    startBloc(server, const RetryPolicy());
    await phone.visits.add(phone.visit('a'));
    bloc.add(const SyncRequested());
    await started.future;

    await phone.visits.add(phone.visit('b'));
    bloc.add(const SyncRequested());
    release.complete();
    await everythingSynced();

    expect(server.calls, 2);
    expect(mostActive, 1);
  });
}
