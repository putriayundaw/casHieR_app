import 'dart:io';
import 'package:cashier_app/utils/constans/colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';

class ReportController extends GetxController {
  final isLoading = false.obs;

  /// CREATE PDF
  pw.Document _createPdf(Map<String, dynamic> data) {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        margin: const pw.EdgeInsets.all(24),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Center(
                child: pw.Text(
                  'STRUK PEMBELIAN',
                  style: pw.TextStyle(
                    fontSize: 22,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),

              pw.SizedBox(height: 16),

              pw.Text('No Struk : ${data['noStruk']}'),
              pw.Text('Tanggal  : ${data['tanggal']}'),

              pw.Divider(),

              ...data['items'].map<pw.Widget>((item) {
                return pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Expanded(
                      child: pw.Text(
                        '${item['nama']} x${item['qty']}',
                      ),
                    ),
                    pw.Text(
                      'Rp ${item['harga'] * item['qty']}',
                    ),
                  ],
                );
              }).toList(),

              pw.Divider(),

              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Text(
                  'Total : Rp ${data['total']}',
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );

    return pdf;
  }

  /// SAVE PDF (NO PERMISSION)
  Future<void> generateAndSavePdf(
    Map<String, dynamic> data,
    String fileName,
  ) async {
    try {
      isLoading.value = true;

      final pdf = _createPdf(data);
      final bytes = await pdf.save();

      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$fileName.pdf');

      await file.writeAsBytes(bytes);

      await OpenFile.open(file.path);

      Get.snackbar(
        'Berhasil',
        'PDF berhasil dibuat',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
        backgroundColor: AppColors.Blue,
        colorText: Colors.white,
        borderRadius: 12,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
        borderRadius: 12,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
