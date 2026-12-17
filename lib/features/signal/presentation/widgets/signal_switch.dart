import 'package:field_visits/features/signal/presentation/bloc/signal_bloc.dart';
import 'package:field_visits/features/signal/presentation/bloc/signal_event.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SignalSwitch extends StatelessWidget {
  const SignalSwitch({super.key});

  @override
  Widget build(BuildContext context) {
    final hasSignal = context.watch<SignalBloc>().state.hasSignal;
    return SwitchListTile(
      secondary: Icon(
        hasSignal ? Icons.signal_cellular_alt : Icons.signal_cellular_off,
      ),
      title: const Text('Simulated signal'),
      subtitle: Text(hasSignal ? 'On' : 'Off'),
      value: hasSignal,
      onChanged: (available) => context
          .read<SignalBloc>()
          .add(SignalToggled(available: available)),
    );
  }
}
