import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../providers/chart_provider.dart';
import '../providers/poll_provider.dart';

class RealtimeChart extends ConsumerWidget {
  const RealtimeChart({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final chartState = ref.watch(chartProvider);

    return Column(
      children: [
        // Chart area
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: chartState.series.isEmpty ||
                    chartState.series.every((s) => s.data.isEmpty)
                ? Center(
                    child: Text(l10n.addRegisterToChartFirst),
                  )
                : LineChart(_buildChartData(chartState)),
          ),
        ),

        // Legend
        _buildLegend(chartState),

        // Controls
        _buildControls(context, ref, chartState),
      ],
    );
  }

  LineChartData _buildChartData(ChartState state) {
    // Calculate X axis range (auto-scrolling window).
    final latestX = state.series.fold<double>(
      0.0,
      (max, s) =>
          s.data.isEmpty ? max : (s.data.last.x > max ? s.data.last.x : max),
    );
    final minX =
        latestX > state.windowSeconds ? latestX - state.windowSeconds : 0.0;
    final maxX =
        latestX > state.windowSeconds ? latestX : state.windowSeconds;

    // Auto-scale Y axis.
    double minY = double.infinity;
    double maxY = double.negativeInfinity;
    for (final s in state.series) {
      for (final spot in s.data) {
        if (spot.x >= minX) {
          if (spot.y < minY) minY = spot.y;
          if (spot.y > maxY) maxY = spot.y;
        }
      }
    }
    if (minY == double.infinity) {
      minY = 0;
      maxY = 100;
    }
    final yRange = maxY - minY;
    final yPadding = yRange == 0 ? 10.0 : yRange * 0.1;

    return LineChartData(
      minX: minX,
      maxX: maxX,
      minY: minY - yPadding,
      maxY: maxY + yPadding,
      lineBarsData: state.series
          .map((s) => LineChartBarData(
                spots: s.data.where((spot) => spot.x >= minX).toList(),
                isCurved: false,
                color: s.color,
                dotData: const FlDotData(show: false),
                barWidth: 2,
              ))
          .toList(),
      titlesData: FlTitlesData(
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 22,
            getTitlesWidget: (value, meta) => Text(
              '${value.toInt()}s',
              style: const TextStyle(fontSize: 10),
            ),
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 50,
            getTitlesWidget: (value, meta) => Text(
              value.toInt().toString(),
              style: const TextStyle(fontSize: 10),
            ),
          ),
        ),
        topTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        rightTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
      ),
      gridData: const FlGridData(show: true),
      borderData: FlBorderData(show: true),
    );
  }

  Widget _buildLegend(ChartState state) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Wrap(
        spacing: 16,
        children: state.series
            .map((s) => Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(width: 12, height: 12, color: s.color),
                    const SizedBox(width: 4),
                    Text(s.label, style: const TextStyle(fontSize: 12)),
                    if (s.data.isNotEmpty)
                      Text(
                        ' (${s.data.last.y.toStringAsFixed(1)})',
                        style: const TextStyle(fontSize: 12),
                      ),
                  ],
                ))
            .toList(),
      ),
    );
  }

  Widget _buildControls(
      BuildContext context, WidgetRef ref, ChartState state) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          FilledButton.icon(
            icon: Icon(state.isRecording
                ? Icons.stop
                : Icons.fiber_manual_record),
            label: Text(state.isRecording ? l10n.stop : l10n.record),
            onPressed: () {
              if (state.isRecording) {
                ref.read(chartProvider.notifier).stopRecording();
              } else {
                ref.read(chartProvider.notifier).startRecording();
              }
            },
            style: FilledButton.styleFrom(
              backgroundColor: state.isRecording ? Colors.red : null,
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: () => ref.read(chartProvider.notifier).clearData(),
            child: Text(l10n.clear),
          ),
          const Spacer(),
          // Window size selector
          DropdownButton<double>(
            value: state.windowSeconds,
            items: [30, 60, 120, 300, 600]
                .map((s) => DropdownMenuItem(
                      value: s.toDouble(),
                      child: Text('${s}s'),
                    ))
                .toList(),
            onChanged: (v) {
              if (v != null) {
                ref.read(chartProvider.notifier).setWindowSize(v);
              }
            },
          ),
        ],
      ),
    );
  }
}

/// Predefined colors for chart series.
const _seriesColors = [
  Colors.blue,
  Colors.red,
  Colors.green,
  Colors.orange,
  Colors.purple,
  Colors.teal,
  Colors.pink,
  Colors.amber,
];

/// Standalone page that hosts the real-time chart.
class ChartPage extends ConsumerWidget {
  const ChartPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final chartState = ref.watch(chartProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.realtimeChart),
        actions: [
          if (chartState.series.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              tooltip: l10n.removeAllSeries,
              onPressed: () {
                final notifier = ref.read(chartProvider.notifier);
                for (var i = chartState.series.length - 1; i >= 0; i--) {
                  notifier.removeSeries(i);
                }
              },
            ),
        ],
      ),
      body: const RealtimeChart(),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddSeriesDialog(context, ref),
        tooltip: l10n.addToChart,
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddSeriesDialog(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final pollState = ref.read(pollProvider);
    final chartState = ref.read(chartProvider);

    if (pollState.definitions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.noDefinitionsAvailable),
        ),
      );
      return;
    }

    if (chartState.series.length >= 8) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.maxSeriesReached)),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        return ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                l10n.selectRegisterToChart,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            for (final def in pollState.definitions) ...[
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Text(
                  def.name.isEmpty
                      ? 'ID:${def.slaveId} FC:${def.functionCode.toString().padLeft(2, '0')} '
                          'Addr:${def.startAddress} Qty:${def.quantity}'
                      : def.name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              for (int i = 0; i < def.quantity; i++)
                ListTile(
                  dense: true,
                  leading: Container(
                    width: 12,
                    height: 12,
                    color: _seriesColors[chartState.series.length % 8],
                  ),
                  title: Text(
                    def.aliases.length > i && def.aliases[i].isNotEmpty
                        ? def.aliases[i]
                        : l10n.register(def.startAddress + i),
                  ),
                  onTap: () {
                    final currentState = ref.read(chartProvider);
                    final color =
                        _seriesColors[currentState.series.length % 8];
                    final label =
                        def.aliases.length > i && def.aliases[i].isNotEmpty
                            ? def.aliases[i]
                            : 'Reg ${def.startAddress + i}';
                    ref
                        .read(chartProvider.notifier)
                        .addSeries(def.id, i, label, color);
                    Navigator.of(ctx).pop();
                  },
                ),
              const Divider(),
            ],
          ],
        );
      },
    );
  }
}
