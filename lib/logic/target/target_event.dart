// lib/logic/target/target_event.dart
import '../../data/models/target/target_model.dart';

abstract class TargetEvent {}

class LoadTargetsEvent extends TargetEvent {}

class AddTargetEvent extends TargetEvent {
  final TargetModel target;

  AddTargetEvent(this.target);
}

class DeleteTargetEvent extends TargetEvent {
  final String id;

  DeleteTargetEvent(this.id);
}
