import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/app_providers.dart';
import 'package:intl/intl.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pzemAsync = ref.watch(pzemStreamProvider);
    final settings = ref.watch(settingsProvider);
    final pricePerKwh = settings['pricePerKwh'] as double;

    return Scaffold(
      appBar: AppBar(title: const Text('Phân tích năng lượng')),
      body: pzemAsync.when(
        data: (data) {
          // For demonstration purposes, we'll calculate mock daily/monthly/yearly based on current accumulated EnergyKwh.
          // In a real scenario, this would be queried from a time-series database.
          double dailyEnergy = data.energyKwh;
          double monthlyEnergy = data.energyKwh * 30; // Mock calculation
          double yearlyEnergy = data.energyKwh * 365; // Mock calculation

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildAnalyticsSection(context, 'Phân tích hàng ngày', dailyEnergy, pricePerKwh, Colors.blue),
              const SizedBox(height: 16),
              _buildAnalyticsSection(context, 'Phân tích hàng tháng', monthlyEnergy, pricePerKwh, Colors.orange),
              const SizedBox(height: 16),
              _buildAnalyticsSection(context, 'Phân tích hàng năm', yearlyEnergy, pricePerKwh, Colors.purple),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, stack) => Center(child: Text('Lỗi: $e')),
      ),
    );
  }

  Widget _buildAnalyticsSection(BuildContext context, String title, double energyKwh, double pricePerKwh, Color color) {
    double cost = energyKwh * pricePerKwh;
    final formatter = NumberFormat.currency(locale: 'vi_VN', symbol: 'VND');

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: color.withOpacity(0.5), width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.analytics, color: color),
                const SizedBox(width: 8),
                Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(color: color)),
              ],
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Tiêu thụ', style: Theme.of(context).textTheme.bodyMedium),
                    Text('${energyKwh.toStringAsFixed(3)} kWh', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Tiền điện dự kiến', style: Theme.of(context).textTheme.bodyMedium),
                    Text(formatter.format(cost), style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: Colors.redAccent)),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
