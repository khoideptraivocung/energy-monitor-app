import 'package:flutter/material.dart';
import '../../services/export_service.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _selectedFilter = 'Day';
  final List<String> _filters = ['Day', 'Month', 'Year'];

  final List<Map<String, dynamic>> _mockHistory = [
    {'date': '2023-10-01', 'energy': 1.2, 'cost': 3600},
    {'date': '2023-10-02', 'energy': 1.5, 'cost': 4500},
    {'date': '2023-10-03', 'energy': 1.1, 'cost': 3300},
    {'date': '2023-10-04', 'energy': 1.4, 'cost': 4200},
  ];

  void _exportPdf() async {
    await ExportService.exportToPdf([]);
  }

  void _exportExcel() async {
    String path = await ExportService.exportToExcel([]);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Excel exported to: $path')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        actions: [
          IconButton(icon: const Icon(Icons.picture_as_pdf), onPressed: _exportPdf, tooltip: 'Export PDF'),
          IconButton(icon: const Icon(Icons.table_chart), onPressed: _exportExcel, tooltip: 'Export Excel'),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SegmentedButton<String>(
              segments: _filters.map((f) => ButtonSegment(value: f, label: Text(f))).toList(),
              selected: {_selectedFilter},
              onSelectionChanged: (Set<String> newSelection) {
                setState(() => _selectedFilter = newSelection.first);
              },
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _mockHistory.length,
              itemBuilder: (context, index) {
                final item = _mockHistory[index];
                return ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.history)),
                  title: Text(item['date']),
                  subtitle: Text('Energy: ${item['energy']} kWh'),
                  trailing: Text('${item['cost']} VND', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
