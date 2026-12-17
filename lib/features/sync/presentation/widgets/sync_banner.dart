import 'package:field_visits/features/sync/presentation/bloc/sync_bloc.dart';
import 'package:field_visits/features/sync/presentation/bloc/sync_event.dart';
import 'package:field_visits/features/sync/presentation/bloc/sync_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// How many visits are waiting, with a way to sync them now. Takes no space
/// when there are none.
class SyncBanner extends StatelessWidget {
  const SyncBanner({super.key, required this.waiting, required this.earlier});

  final int waiting;

  /// How many of [waiting] are from before today.
  final int earlier;

  @override
  Widget build(BuildContext context) {
    if (waiting == 0) return const SizedBox.shrink();
    final isSyncing = context.watch<SyncBloc>().state == SyncState.syncing;
    return ListTile(
      title: Text('$waiting waiting to sync'),
      subtitle: Text(
        earlier > 0
            ? 'Saved on this phone. Includes $earlier from before today.'
            : 'Saved on this phone.',
      ),
      trailing: TextButton(
        onPressed: isSyncing
            ? null
            : () =>
                context.read<SyncBloc>().add(const SyncRequested(force: true)),
        child: Text(isSyncing ? 'Syncing…' : 'Sync now'),
      ),
    );
  }
}
