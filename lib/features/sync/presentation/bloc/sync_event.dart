import 'package:equatable/equatable.dart';

sealed class SyncEvent extends Equatable {
  const SyncEvent();

  @override
  List<Object?> get props => [];
}

/// Upload whatever is due. With [force], try everything unsynced now.
final class SyncRequested extends SyncEvent {
  const SyncRequested({this.force = false});

  final bool force;

  @override
  List<Object?> get props => [force];
}
