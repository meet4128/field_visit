import 'dart:async';

import 'package:field_visits/core/error/failure.dart';
import 'package:field_visits/features/sync/domain/retry_policy.dart';
import 'package:field_visits/features/sync/domain/usecases/sync_visits.dart';
import 'package:field_visits/features/visits/domain/entities/sync_problem.dart';
import 'package:field_visits/features/visits/domain/entities/visit.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_phone.dart';
import '../../helpers/test_server.dart';

void main() {
  late TestPhone phone;
  late TestServer server;

  SyncVisits syncWith([RetryPolicy policy = const RetryPolicy()]) =>
      SyncVisits(phone.visits, server, policy, phone.now);

  Future<void> noSignal(Visit _) async => throw const NoSignalFailure();

  setUp(() async {
    phone = await TestPhone.start();
    server = TestServer();
  });
  tearDown(() => phone.dispose());

  test('a successful upload marks the visit synced and is not repeated',
      () async {
    await phone.visits.add(phone.visit('a'));
    final sync = syncWith();

    expect(await sync(), isNull);
    await sync(force: true);

    expect((await phone.read('a')).status, SyncStatus.synced);
    expect(server.calls, 1);
  });

  test('a failed upload is kept and retried only once its backoff has passed',
      () async {
    await phone.visits.add(phone.visit('a'));
    server.onRequest = noSignal;
    final sync = syncWith();

    final nextRun = await sync();
    final failed = await phone.read('a');
    expect(failed.status, SyncStatus.retrying);
    expect(failed.lastProblem, SyncProblem.noSignal);
    expect(nextRun, phone.time.add(const Duration(seconds: 2)));

    server.onRequest = null;
    await sync();
    expect(server.calls, 1, reason: 'still backing off');

    phone.time = nextRun!;
    await sync();
    expect((await phone.read('a')).status, SyncStatus.synced);
  });

  test('a lost reply is retried with the same id, so no duplicate', () async {
    await phone.visits.add(phone.visit('a'));
    server.onReply = noSignal;
    final sync = syncWith();

    await sync();
    expect((await phone.read('a')).status, SyncStatus.retrying);

    server.onReply = null;
    await sync(force: true);

    expect(server.calls, 2);
    expect(server.stored, {'a'});
    expect((await phone.read('a')).status, SyncStatus.synced);
  });

  test('one failing visit does not block the others', () async {
    await phone.visits.add(phone.visit('bad'));
    await phone.visits.add(phone.visit('good'));
    server.onRequest = (visit) async {
      if (visit.id == 'bad') throw Exception('rejected');
    };

    await syncWith()();

    expect((await phone.read('bad')).lastProblem, SyncProblem.other);
    expect((await phone.read('good')).status, SyncStatus.synced);
  });

  test('a hung request times out and is retried later', () async {
    await phone.visits.add(phone.visit('a'));
    server.onRequest = (_) => Completer<void>().future;

    await syncWith(
      const RetryPolicy(uploadTimeout: Duration(milliseconds: 10)),
    )();

    expect((await phone.read('a')).lastProblem, SyncProblem.timedOut);
  });

  test("yesterday's visit still syncs today", () async {
    await phone.visits.add(phone.visit('old'));
    phone.time = phone.time.add(const Duration(days: 1));

    await syncWith()();

    expect(server.stored, {'old'});
  });

  test('backoff doubles and is capped', () {
    expect([1, 2, 3, 50].map(const RetryPolicy().delayAfter), const [
      Duration(seconds: 2),
      Duration(seconds: 4),
      Duration(seconds: 8),
      Duration(minutes: 5),
    ]);
  });
}
