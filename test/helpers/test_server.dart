import 'package:field_visits/features/sync/domain/repositories/visit_uploader.dart';
import 'package:field_visits/features/visits/domain/entities/visit.dart';

/// A server that keeps one row per id, as the real one must.
class TestServer implements VisitUploader {
  final stored = <String>{};
  int calls = 0;

  /// Runs before the visit is stored; throw to lose the request.
  Future<void> Function(Visit visit)? onRequest;

  /// Runs after the visit is stored; throw to lose the reply.
  Future<void> Function(Visit visit)? onReply;

  @override
  Future<void> upload(Visit visit) async {
    calls++;
    await onRequest?.call(visit);
    stored.add(visit.id);
    await onReply?.call(visit);
  }
}
