// lib/presentation/screens/auth/streaks/streak_heat_map_widget.dart

import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_heatmap_calendar/flutter_heatmap_calendar.dart';

class StreakHeatmapWidget extends StatefulWidget {
  final Map<DateTime, int> dataset;
  final Function(DateTime)? onDayTap;

  const StreakHeatmapWidget({super.key, required this.dataset, this.onDayTap});

  bool isToday(DateTime d) {
    final t = DateTime.now();
    return d.year == t.year && d.month == t.month && d.day == t.day;
  }

  @override
  State<StreakHeatmapWidget> createState() => _StreakHeatmapWidgetState();
}

class _StreakHeatmapWidgetState extends State<StreakHeatmapWidget> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    // Safe dataset
    final safeData = widget.dataset.isEmpty
        ? {DateTime.now(): 0}
        : widget.dataset;

    return SizedBox(
      height: 240,
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(
          dragDevices: {
            PointerDeviceKind.mouse,
            PointerDeviceKind.touch,
            PointerDeviceKind.trackpad,
            PointerDeviceKind.stylus,
          },
          scrollbars: false,
        ),

        child: Listener(
          // Mouse wheel → horizontal scroll conversion
          onPointerSignal: (event) {
            if (event is PointerScrollEvent) {
              _scrollController.jumpTo(
                _scrollController.offset + event.scrollDelta.dy,
              );
            }
          },

          child: Scrollbar(
            controller: _scrollController,
            thumbVisibility: true,
            trackVisibility: true,
            thickness: 8,

            child: SingleChildScrollView(
              controller: _scrollController,
              scrollDirection: Axis.horizontal,

              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HeatMap(
                    startDate: DateTime(DateTime.now().year, 1, 1),
                    endDate: DateTime(DateTime.now().year, 12, 31),
                    datasets: safeData,

                    size: 22,
                    margin: const EdgeInsets.all(3),

                    colorMode: ColorMode.opacity,
                    showColorTip: false,

                    defaultColor: cs.surfaceContainerHighest,

                    colorsets: {
                      1: cs.primary.withValues(alpha: 0.25),
                      2: cs.primary.withValues(alpha: 0.50),
                      3: cs.primary.withValues(alpha: 0.75),
                      4: cs.primary.withValues(alpha: 0.10),
                    },

                    onClick: (date) {
                      widget.onDayTap?.call(date);
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
