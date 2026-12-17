import 'dart:io';

import 'package:field_visits/features/visits/data/datasources/visit_local_data_source.dart';
import 'package:field_visits/features/visits/data/repositories/visit_repository_impl.dart';
import 'package:field_visits/features/visits/domain/entities/visit.dart';
import 'package:field_visits/features/visits/domain/entities/visit_outcome.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// A real SQLite file and a clock the test controls.
class TestPhone {
  TestPhone._(this._dir);

  final Directory _dir;
  DateTime time = DateTime(2026, 1, 15, 12);
  late VisitLocalDataSource _local;
  late VisitRepositoryImpl visits;

  static Future<TestPhone> start() async {
    sqfliteFfiInit();
    final phone =
        TestPhone._(await Directory.systemTemp.createTemp('field_visits_test'));
    phone._open();
    return phone;
  }

  void _open() {
    _local = VisitLocalDataSource(
      factory: databaseFactoryFfi,
      path: p.join(_dir.path, 'visits.db'),
    );
    visits = VisitRepositoryImpl(_local);
  }

  DateTime now() => time;

  Future<void> restartApp() async {
    await _local.close();
    _open();
  }

  Future<void> dispose() async {
    await _local.close();
    await _dir.delete(recursive: true);
  }

  Visit visit(String id) => Visit(
        id: id,
        shopName: 'Shop $id',
        outcome: VisitOutcome.orderPlaced,
        note: 'note',
        createdAt: time,
      );

  Future<Visit> read(String id) async =>
      (await visits.forDay(time)).singleWhere((v) => v.id == id);
}
