import 'package:field_visits/core/error/failure.dart';
import 'package:field_visits/features/visits/data/datasources/visit_local_data_source.dart';
import 'package:field_visits/features/visits/data/repositories/visit_repository_impl.dart';
import 'package:field_visits/features/visits/domain/entities/sync_problem.dart';
import 'package:field_visits/features/visits/domain/entities/visit_outcome.dart';
import 'package:field_visits/features/visits/domain/usecases/get_today_visits.dart';
import 'package:field_visits/features/visits/domain/usecases/log_visit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../helpers/test_phone.dart';

void main() {
  late TestPhone phone;

  setUp(() async => phone = await TestPhone.start());
  tearDown(() => phone.dispose());

  test('visits and their retry state survive a restart', () async {
    final failed = phone.visit('a').markFailed(
          SyncProblem.timedOut,
          nextAttemptAt: phone.time.add(const Duration(seconds: 2)),
        );
    await phone.visits.add(phone.visit('a'));
    await phone.visits.update(failed);

    await phone.restartApp();

    expect(await phone.read('a'), failed);
    expect(await phone.visits.unsynced(), [failed]);
  });

  test('a logged visit is trimmed, stamped and unsynced', () async {
    await LogVisit(phone.visits, phone.now, () => 'id-1')(
      shopName: ' Corner Shop ',
      outcome: VisitOutcome.followUp,
      note: ' call back ',
    );

    final visit = await phone.read('id-1');
    expect(visit.shopName, 'Corner Shop');
    expect(visit.note, 'call back');
    expect(visit.createdAt, phone.time);
    expect(visit.syncedAt, isNull);
  });

  test("today leaves out yesterday's visit but counts it as waiting", () async {
    await phone.visits.add(phone.visit('old'));
    phone.time = phone.time.add(const Duration(days: 1));
    await phone.visits.add(phone.visit('new'));

    final today = await GetTodayVisits(phone.visits, phone.now)();

    expect(today.visits.map((v) => v.id), ['new']);
    expect(today.earlierUnsynced, 1);
    expect(today.waiting, 2);
  });

  test('database errors surface as a StorageFailure', () async {
    final broken = VisitRepositoryImpl(VisitLocalDataSource(
      factory: databaseFactoryFfi,
      path: '/dev/null/nope/visits.db',
    ));

    await expectLater(broken.unsynced(), throwsA(isA<StorageFailure>()));
    await expectLater(
      broken.add(phone.visit('a')),
      throwsA(isA<StorageFailure>()),
    );
  });
}
