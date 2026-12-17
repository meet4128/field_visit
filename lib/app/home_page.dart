import 'package:field_visits/features/signal/presentation/widgets/signal_switch.dart';
import 'package:field_visits/features/sync/presentation/bloc/sync_bloc.dart';
import 'package:field_visits/features/sync/presentation/bloc/sync_event.dart';
import 'package:field_visits/features/sync/presentation/widgets/sync_banner.dart';
import 'package:field_visits/features/visits/presentation/today/bloc/today_visits_bloc.dart';
import 'package:field_visits/features/visits/presentation/today/bloc/today_visits_event.dart';
import 'package:field_visits/features/visits/presentation/today/bloc/today_visits_state.dart';
import 'package:field_visits/features/visits/presentation/today/widgets/today_visits_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Today's visits. Puts the signal, sync and visits features on one screen and
/// connects them, so they need not know about each other.
class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.logVisitPage});

  final WidgetBuilder logVisitPage;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _catchUp);
    _catchUp();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  /// On launch and on return to the app: the day may have changed, and the
  /// signal may be back.
  void _catchUp() {
    context.read<TodayVisitsBloc>().add(const TodayVisitsRequested());
    context.read<SyncBloc>().add(const SyncRequested(force: true));
  }

  Future<void> _logVisit() async {
    final sync = context.read<SyncBloc>();
    final saved = await Navigator.of(context)
        .push(MaterialPageRoute<bool>(builder: widget.logVisitPage));
    if ((saved ?? false) && !sync.isClosed) sync.add(const SyncRequested());
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text("Today's visits")),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _logVisit,
          icon: const Icon(Icons.add),
          label: const Text('Log visit'),
        ),
        body: Column(
          children: [
            const SignalSwitch(),
            BlocBuilder<TodayVisitsBloc, TodayVisitsState>(
              builder: (_, state) => switch (state) {
                TodayVisitsLoaded(:final today) => SyncBanner(
                    waiting: today.waiting,
                    earlier: today.earlierUnsynced,
                  ),
                _ => const SizedBox.shrink(),
              },
            ),
            const Divider(height: 1),
            const Expanded(child: TodayVisitsView()),
          ],
        ),
      );
}
