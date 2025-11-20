// lib/data/repositories/target/target_repository.dart
import '../../models/target/target_model.dart';
import '../../../core/services/target_service.dart';

class TargetRepository {
  final TargetService _service = TargetService();

  Future<List<TargetModel>> getTargets() {
    return _service.fetchTargets();
  }

  Future<void> addTarget(TargetModel target) {
    return _service.addTarget(target);
  }

  Future<void> deleteTarget(String id) {
    return _service.deleteTarget(id);
  }
}
