import 'package:equatable/equatable.dart';

class SignalState extends Equatable {
  const SignalState({required this.hasSignal});

  final bool hasSignal;

  @override
  List<Object?> get props => [hasSignal];
}
