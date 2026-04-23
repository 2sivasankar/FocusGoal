// lib/logic/target/target_state.dart

import '../../data/models/target/target_model.dart';

abstract class TargetState {}

class TargetInitial extends TargetState {}

class TargetLoading extends TargetState {}

class TargetLoaded extends TargetState {
  final List<TargetModel> targets;

  TargetLoaded(this.targets);
}

class TargetError extends TargetState {
  final String message;

  TargetError(this.message);
}
