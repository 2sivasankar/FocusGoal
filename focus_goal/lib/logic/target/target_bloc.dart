//lib/logic/target/target_block.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'target_event.dart';
import 'target_state.dart';
import '../../data/repositories/target/target_repository.dart';

class TargetBloc extends Bloc<TargetEvent, TargetState> {
  final TargetRepository repository;

  TargetBloc(this.repository) : super(TargetInitial()) {
    on<LoadTargetsEvent>(_onLoadTargets);
    on<AddTargetEvent>(_onAddTarget);
    on<DeleteTargetEvent>(_onDeleteTarget);
  }

  Future<void> _onLoadTargets(
    LoadTargetsEvent event,
    Emitter<TargetState> emit,
  ) async {
    emit(TargetLoading());
    final list = await repository.getTargets();
    emit(TargetLoaded(list));
  }

  Future<void> _onAddTarget(
    AddTargetEvent event,
    Emitter<TargetState> emit,
  ) async {
    emit(TargetLoading());

    await repository.addTarget(event.target);
    final list = await repository.getTargets();
    emit(TargetLoaded(list));
  }

  Future<void> _onDeleteTarget(
    DeleteTargetEvent event,
    Emitter<TargetState> emit,
  ) async {
    emit(TargetLoading());
    await repository.deleteTarget(event.id);
    final list = await repository.getTargets();
    emit(TargetLoaded(list));
  }
}
