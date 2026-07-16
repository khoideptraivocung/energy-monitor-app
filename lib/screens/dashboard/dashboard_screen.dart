import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/app_providers.dart';
import '../../models/models.dart';
import 'package:intl/intl.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pzemAsync = ref.watch(pzemStreamProvider);
    final controlAsync = ref.watch(controlStreamProvider);
    final settings = ref.watch(settingsProvider);
    final pricePerKwh = settings['pricePerKwh'] as double;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bảng điều khiển'),
        actions: [
          pzemAsync.when(
            data: (_) => const Icon(Icons.wifi, color: Colors.green),
            loading: () => const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            error: (_, __) => const Icon(Icons.wifi_off, color: Colors.red),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {},
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            pzemAsync.when(
              data: (data) {
                final timeFormatter = DateFormat('yyyy-MM-dd HH:mm:ss');
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Cập nhật cuối: ${timeFormatter.format(data.lastUpdate)}',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 16),
                    _buildLoadIdentificationCard(context, data),
                    const SizedBox(height: 16),
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 1.2,
                      children: [
                        _buildDataCard(context, 'Điện áp', '${data.voltage.toStringAsFixed(1)} V', Icons.bolt, Colors.amber),
                        _buildDataCard(context, 'Dòng điện', '${data.current.toStringAsFixed(2)} A', Icons.waves, Colors.blue),
                        _buildDataCard(context, 'Công suất', '${data.power.toStringAsFixed(1)} W', Icons.power, Colors.red),
                        _buildDataCard(context, 'Tần số', '${data.frequency.toStringAsFixed(1)} Hz', Icons.timeline, Colors.cyan),
                        _buildDataCard(context, 'Hệ số PF', data.powerFactor.toStringAsFixed(2), Icons.speed, Colors.purple),
                        _buildDataCard(context, 'Góc pha', '${data.phaseAngle.toStringAsFixed(1)}°', Icons.architecture, Colors.indigo),
                        _buildDataCard(context, 'Năng lượng', '${data.energy.toStringAsFixed(1)} Wh', Icons.battery_charging_full, Colors.green),
                        _buildDataCard(context, 'Số điện', '${data.energyKwh.toStringAsFixed(3)} kWh', Icons.battery_std, Colors.teal),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildCostCard(context, data.energyKwh, pricePerKwh),
                  ],
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, stack) => Center(child: Text('Error: $e')),
            ),
            const SizedBox(height: 24),
            controlAsync.when(
              data: (control) {
                bool isLoadRunning = control.relay == 0;
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Bảng điều khiển', style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 16),
                        ListTile(
                          title: const Text('Điều khiển tải'),
                          subtitle: Text(
                            isLoadRunning ? 'Đang chạy' : 'Đang tắt',
                            style: TextStyle(
                              color: isLoadRunning ? Colors.green : Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          trailing: Switch(
                            value: isLoadRunning,
                            onChanged: (val) {
                              ref.read(firebaseServiceProvider).setRelay(val ? 0 : 1);
                            },
                          ),
                        ),
                        const Divider(),
                        ListTile(
                          title: const Text('Reset năng lượng'),
                          subtitle: const Text('Reset tất cả các chỉ số về 0'),
                          trailing: ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                            onPressed: () {
                              _showResetDialog(context, ref);
                            },
                            child: const Text('RESET', style: TextStyle(color: Colors.white)),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadIdentificationCard(BuildContext context, PzemData data) {
    Color cardColor;
    IconData icon;
    String type = data.loadType;

    if (data.current < 0.05) {
      cardColor = Colors.grey;
      icon = Icons.power_settings_new;
    } else if (type == 'Thiết Bị Sinh Nhiệt') {
      cardColor = Colors.orange;
      icon = Icons.heat_pump;
    } else if (type == 'Đèn Học / Sạc ĐT') {
      cardColor = Colors.amber;
      icon = Icons.lightbulb;
    } else if (type == 'Quạt Máy / Động Cơ') {
      cardColor = Colors.blue;
      icon = Icons.toys; // Dùng icon toys cho quạt/động cơ
    } else if (data.powerFactor >= 0.95) {
      cardColor = Colors.orangeAccent;
      icon = Icons.bolt;
    } else {
      cardColor = Colors.blueAccent;
      icon = Icons.settings_input_component;
    }

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: cardColor.withOpacity(0.5), width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: cardColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: cardColor, size: 32),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Nhận diện tải',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  Text(
                    data.loadType,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: cardColor,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    data.loadDescription,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataCard(BuildContext context, String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(title, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 4),
            Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildCostCard(BuildContext context, double energyKwh, double pricePerKwh) {
    double cost = energyKwh * pricePerKwh;
    final formatter = NumberFormat.currency(locale: 'vi_VN', symbol: 'VND');
    return Card(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Tổng tiền', style: Theme.of(context).textTheme.titleMedium),
                Text(
                  formatter.format(cost),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      ),
                ),
              ],
            ),
            Icon(Icons.attach_money, size: 48, color: Theme.of(context).colorScheme.primary),
          ],
        ),
      ),
    );
  }

  void _showResetDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset năng lượng'),
        content: const Text('Bạn có chắc chắn muốn reset bộ đếm năng lượng? Hành động này không thể hoàn tác.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('HỦY'),
          ),
          TextButton(
            onPressed: () {
              ref.read(firebaseServiceProvider).resetEnergy();
              Navigator.pop(ctx);
            },
            child: const Text('RESET', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
