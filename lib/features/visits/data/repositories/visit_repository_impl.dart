import 'dart:async';

import 'package:field_visits/core/error/failure.dart';
import 'package:field_visits/features/visits/data/datasources/visit_local_data_source.dart';
import 'package:field_visits/features/visits/data/models/visit_row.dart';
import 'package:field_visits/features/visits/domain/entities/visit.dart';
import 'package:field_visits/features/visits/domain/repositories/visit_repository.dart';

class VisitRepositoryImpl implements VisitRepository {
  VisitRepositoryImpl(this._local);

  final VisitLocalDataSource _local;
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<void> add(Visit visit) async {
    await _guard(() => _local.insert(VisitRow.fromEntity(visit)));
    _changes.add(null);
  }

  @override
  Future<void> update(Visit visit) async {
    await _guard(() => _local.update(VisitRow.fromEntity(visit)));
    _changes.add(null);
  }

  @override
  Future<List<Visit>> forDay(DateTime day) => _guard(() async {
        final rows = await _local.createdBetween(
          DateTime(day.year, day.month, day.day),
          DateTime(day.year, day.month, day.day + 1),
        );
        return rows.map(VisitRow.toEntity).toList();
      });

  @override
  Future<List<Visit>> unsynced() => _guard(() async {
        final rows = await _local.unsynced();
        return rows.map(VisitRow.toEntity).toList();
      });

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (e, stack) {
      Error.throwWithStackTrace(StorageFailure(e), stack);
    }
  }
}
