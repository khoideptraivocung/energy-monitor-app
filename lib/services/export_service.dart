import 'dart:io';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/models.dart';

class ExportService {
  static Future<void> exportToPdf(List<PzemData> historyData) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            children: [
              pw.Header(level: 0, child: pw.Text('Bao cao lich su nang luong')),
              pw.Table.fromTextArray(
                context: context,
                data: const <List<String>>[
                  <String>['Ngay', 'Nang luong (kWh)', 'Chi phi (VND)'],
                  // Dummy data for demo
                  <String>['2023-10-01', '1.2', '3600'],
                  <String>['2023-10-02', '1.5', '4500'],
                  <String>['2023-10-03', '1.1', '3300'],
                ],
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  static Future<String> exportToExcel(List<PzemData> historyData) async {
    var excel = Excel.createExcel();
    Sheet sheetObject = excel['Sheet1'];

    sheetObject.appendRow([
      TextCellValue('Ngày'),
      TextCellValue('Năng lượng (kWh)'),
      TextCellValue('Chi phí (VND)')
    ]);

    // Mock data
    sheetObject.appendRow([TextCellValue('2023-10-01'), DoubleCellValue(1.2), IntCellValue(3600)]);
    sheetObject.appendRow([TextCellValue('2023-10-02'), DoubleCellValue(1.5), IntCellValue(4500)]);
    sheetObject.appendRow([TextCellValue('2023-10-03'), DoubleCellValue(1.1), IntCellValue(3300)]);

    var fileBytes = excel.save();
    var directory = await getApplicationDocumentsDirectory();
    File file = File('${directory.path}/energy_history.xlsx');

    if (fileBytes != null) {
      await file.writeAsBytes(fileBytes);
    }
    return file.path;
  }
}
