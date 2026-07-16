import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/app_providers.dart';
import 'dart:math' as math;

class ChartsScreen extends ConsumerStatefulWidget {
  const ChartsScreen({super.key});

  @override
  ConsumerState<ChartsScreen> createState() => _ChartsScreenState();
}

class _ChartsScreenState extends ConsumerState<ChartsScreen> {
  final List<FlSpot> _voltageSpots = [];
  final List<FlSpot> _currentSpots = [];
  final List<FlSpot> _powerSpots = [];
  double _time = 0;

  @override
  Widget build(BuildContext context) {
    ref.listen(pzemStreamProvider, (previous, next) {
      if (next.hasValue && next.value != null) {
        setState(() {
          _time += 1;
          _voltageSpots.add(FlSpot(_time, next.value!.voltage));
          _currentSpots.add(FlSpot(_time, next.value!.current));
          _powerSpots.add(FlSpot(_time, next.value!.power));
          
          if (_voltageSpots.length > 20) {
            _voltageSpots.removeAt(0);
            _currentSpots.removeAt(0);
            _powerSpots.removeAt(0);
          }
        });
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Biểu đồ thời gian thực')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildChart('Điện áp (V)', _voltageSpots, Colors.amber, 200, 250),
          const SizedBox(height: 24),
          _buildChart('Dòng điện (A)', _currentSpots, Colors.blue, 0, 5),
          const SizedBox(height: 24),
          _buildChart('Công suất (W)', _powerSpots, Colors.red, 0, 1000),
        ],
      ),
    );
  }

  Widget _buildChart(String title, List<FlSpot> spots, Color color, double minY, double maxY) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: spots.isEmpty
                  ? const Center(child: Text('Đang chờ dữ liệu...'))
                  : LineChart(
                      LineChartData(
                        gridData: const FlGridData(show: true, drawVerticalLine: false),
                        titlesData: const FlTitlesData(
                          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        ),
                        borderData: FlBorderData(show: false),
                        minX: spots.first.x,
                        maxX: spots.last.x,
                        minY: minY,
                        maxY: maxY,
                        lineBarsData: [
                          LineChartBarData(
                            spots: spots,
                            isCurved: true,
                            color: color,
                            barWidth: 3,
                            isStrokeCapRound: true,
                            dotData: const FlDotData(show: false),
                            belowBarData: BarAreaData(
                              show: true,
                              color: color.withOpacity(0.2),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
