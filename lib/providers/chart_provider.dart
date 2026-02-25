import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/register_data.dart';

class ChartSeries {
  final String definitionId;
  final int registerIndex;
  final String label;
  final Color color;
  final List<FlSpot> data; // x=seconds since start, y=value

  ChartSeries({
    required this.definitionId,
    required this.registerIndex,
    required this.label,
    required this.color,
    this.data = const [],
  });
}

class ChartState {
  final List<ChartSeries> series;
  final bool isRecording;
  final DateTime? startTime;
  final double windowSeconds; // X-axis window size (default 60)

  const ChartState({
    this.series = const [],
    this.isRecording = false,
    this.startTime,
    this.windowSeconds = 60,
  });

  ChartState copyWith({
    List<ChartSeries>? series,
    bool? isRecording,
    DateTime? startTime,
    double? windowSeconds,
    bool clearStartTime = false,
  }) {
    return ChartState(
      series: series ?? this.series,
      isRecording: isRecording ?? this.isRecording,
      startTime: clearStartTime ? null : (startTime ?? this.startTime),
      windowSeconds: windowSeconds ?? this.windowSeconds,
    );
  }
}

class ChartNotifier extends StateNotifier<ChartState> {
  ChartNotifier() : super(const ChartState());

  void addSeries(String defId, int regIndex, String label, Color color) {
    if (state.series.length >= 8) return; // Max 8 series
    // Don't add duplicate series.
    final exists = state.series.any(
      (s) => s.definitionId == defId && s.registerIndex == regIndex,
    );
    if (exists) return;

    state = state.copyWith(
      series: [
        ...state.series,
        ChartSeries(
          definitionId: defId,
          registerIndex: regIndex,
          label: label,
          color: color,
        ),
      ],
    );
  }

  void removeSeries(int index) {
    if (index < 0 || index >= state.series.length) return;
    state = state.copyWith(
      series: List<ChartSeries>.from(state.series)..removeAt(index),
    );
  }

  void startRecording() {
    state = state.copyWith(
      isRecording: true,
      startTime: DateTime.now(),
    );
  }

  void stopRecording() {
    state = state.copyWith(isRecording: false);
  }

  void clearData() {
    state = state.copyWith(
      series: state.series
          .map((s) => ChartSeries(
                definitionId: s.definitionId,
                registerIndex: s.registerIndex,
                label: s.label,
                color: s.color,
                data: [],
              ))
          .toList(),
    );
  }

  /// Called periodically by the poll to add new data points.
  void addDataPoints(Map<String, List<RegisterValue>> registerData) {
    if (!state.isRecording || state.startTime == null) return;
    final elapsed =
        DateTime.now().difference(state.startTime!).inMilliseconds / 1000.0;

    final updatedSeries = state.series.map((s) {
      final values = registerData[s.definitionId];
      if (values == null || s.registerIndex >= values.length) return s;
      final value = values[s.registerIndex].rawValue.toDouble();
      final newData = [...s.data, FlSpot(elapsed, value)];
      // Keep max 10000 points per series.
      final trimmed = newData.length > 10000
          ? newData.sublist(newData.length - 10000)
          : newData;
      return ChartSeries(
        definitionId: s.definitionId,
        registerIndex: s.registerIndex,
        label: s.label,
        color: s.color,
        data: trimmed,
      );
    }).toList();

    state = state.copyWith(series: updatedSeries);
  }

  void setWindowSize(double seconds) {
    state = state.copyWith(windowSeconds: seconds);
  }
}

final chartProvider =
    StateNotifierProvider<ChartNotifier, ChartState>((ref) => ChartNotifier());
