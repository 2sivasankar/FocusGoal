//focus_goal/lib/data/models/masterplantask/master_plan_task_model.dart
class MasterPlanTask {
  String id;
  String taskName;
  DateTime date;

  // Expected
  double learningTime;
  double executionTime;
  double bufferTime;
  double learningFactor;

  // Actual
  double? actualTime;

  // Review
  String? reviewSummary;
  String? result;
  String? approach;
  int? rating;
  MasterPlanTask({
    required this.id,
    required this.taskName,
    required this.date,
    required this.learningTime,
    required this.executionTime,
    required this.bufferTime,
    required this.learningFactor,
    this.actualTime,
    this.reviewSummary,
    this.approach,
    this.rating,
    this.result,
  });

  // Convert to Firebase Map
  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "taskName": taskName,
      "date": date.toIso8601String(),
      "learningTime": learningTime,
      "executionTime": executionTime,
      "bufferTime": bufferTime,
      "learningFactor": learningFactor,
      "actualTime": actualTime,
      "reviewSummary": reviewSummary,
      "result": result,
      "approach": approach,
      "rating": rating,
    };
  }

  // Convert from Firebase Map
  factory MasterPlanTask.fromMap(Map<String, dynamic> map, String docId) {
    return MasterPlanTask(
      id: docId,
      taskName: map["taskName"] ?? "",
      date: DateTime.tryParse(map["date"] ?? "") ?? DateTime.now(),
      learningTime: (map["learningTime"] ?? 0).toDouble(),
      executionTime: (map["executionTime"] ?? 0).toDouble(),
      bufferTime: (map["bufferTime"] ?? 0).toDouble(),
      learningFactor: (map["learningFactor"] ?? 0).toDouble(),
      actualTime: map["actualTime"] != null
          ? (map["actualTime"]).toDouble()
          : null,
      reviewSummary: map["reviewSummary"],
      result: map["result"],
      approach: map["approach"],
      rating: map["rating"],
    );
  }

  // CopyWith for updates
  MasterPlanTask copyWith({
    String? id,
    String? taskName,
    DateTime? date,
    double? learningTime,
    double? executionTime,
    double? bufferTime,
    double? learningFactor,
    double? actualTime,
    String? reviewSummary,
    String? result,
    String? approach,
    int? rating,
  }) {
    return MasterPlanTask(
      id: id ?? this.id,
      taskName: taskName ?? this.taskName,
      date: date ?? this.date,
      learningTime: learningTime ?? this.learningTime,
      executionTime: executionTime ?? this.executionTime,
      bufferTime: bufferTime ?? this.bufferTime,
      learningFactor: learningFactor ?? this.learningFactor,
      actualTime: actualTime ?? this.actualTime,
      reviewSummary: reviewSummary ?? this.reviewSummary,
      result: result ?? this.result,
      approach: approach ?? this.approach,
      rating: rating ?? this.rating,
    );
  }
}
