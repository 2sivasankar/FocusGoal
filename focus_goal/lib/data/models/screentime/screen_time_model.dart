class ScreenTimeModel {
  final int screenTime;
  final int activeTime;
  final int idleTime;

  ScreenTimeModel({
    required this.screenTime,
    required this.activeTime,
    required this.idleTime,
  });

  factory ScreenTimeModel.fromMap(Map data) {
    return ScreenTimeModel(
      screenTime: data["screenTime"] ?? 0,
      activeTime: data["activeTime"] ?? 0,
      idleTime: data["idleTime"] ?? 0,
    );
  }
}
