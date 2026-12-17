import 'package:bloc_test/bloc_test.dart';
import 'package:field_visits/features/signal/data/simulated_signal.dart';
import 'package:field_visits/features/signal/presentation/bloc/signal_bloc.dart';
import 'package:field_visits/features/signal/presentation/bloc/signal_event.dart';
import 'package:field_visits/features/signal/presentation/bloc/signal_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late SimulatedSignal signal;

  setUp(() => signal = SimulatedSignal());

  test('starts from the repository value', () {
    signal.setSignal(available: false);
    expect(SignalBloc(signal).state, const SignalState(hasSignal: false));
  });

  blocTest<SignalBloc, SignalState>(
    'toggling drives the repository, which reports the new value back',
    build: () => SignalBloc(signal),
    act: (bloc) => bloc.add(const SignalToggled(available: false)),
    expect: () => const [SignalState(hasSignal: false)],
  );

  blocTest<SignalBloc, SignalState>(
    'follows a change that comes from outside the bloc',
    build: () => SignalBloc(signal),
    act: (_) => signal.setSignal(available: false),
    expect: () => const [SignalState(hasSignal: false)],
  );

  blocTest<SignalBloc, SignalState>(
    'a no-op toggle emits nothing',
    build: () => SignalBloc(signal),
    act: (bloc) => bloc.add(const SignalToggled(available: true)),
    expect: () => const <SignalState>[],
  );
}
