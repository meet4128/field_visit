import 'package:field_visits/features/visits/domain/entities/visit.dart';

abstract interface class VisitUploader {
  /// Completes once the server has stored [visit]; throws otherwise.
  /// Must be safe to call twice with the same visit id.
  Future<void> upload(Visit visit);
}
