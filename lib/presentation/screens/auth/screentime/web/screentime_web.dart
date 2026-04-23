//screentime_web.dart
import 'package:flutter/material.dart';
import '../widget/screen_time_chart_widget.dart';
import '../../../../../data/models/screentime/screen_time_model.dart';
import '../../../../../core/services/screentime/web_screen_time_service.dart';

class ScreenTimeWebPage extends StatefulWidget {
  const ScreenTimeWebPage({super.key});

  @override
  State<ScreenTimeWebPage> createState() => _ScreenTimeWebPageState();
}

class _ScreenTimeWebPageState extends State<ScreenTimeWebPage> {
  final WebScreenTimeService service = WebScreenTimeService();

  List<String> dates = [];
  List<double> hours = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadScreenTime();
  }

  Future<void> loadScreenTime() async {
    final List<Map<String, dynamic>> last7 = await service.getLast7Days();

    // Convert Firebase data -> chart data
    dates = last7
        .map((e) => e["date"] as String)
        .toList()
        .reversed
        .toList(); // oldest → newest

    hours = last7
        .map((e) {
          final ScreenTimeModel model = e["data"];
          return (model.screenTime / 3600).toDouble(); // seconds → hours
        })
        .toList()
        .reversed
        .toList();

    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Web Screen Time"),
        backgroundColor: Colors.green,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: ScreenTimeChartWidget(dates: dates, hours: hours),
            ),
    );
  }
}
