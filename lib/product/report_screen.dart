import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cashier_app/controller/report_controller.dart';

class StrukPage extends StatelessWidget {
  StrukPage({super.key});

  final ReportController reportController =
      Get.put(ReportController());

  final Map<String, dynamic> strukData = {
    'noStruk': 'SPT-0001',
    'tanggal': '13 Jan 2026',
    'items': [
      {'nama': 'Sepatu Adidas Ultraboost', 'qty': 1, 'harga': 1800000},
      {'nama': 'Sepatu Puma RS-X', 'qty': 1, 'harga': 1500000},
      {'nama': 'Sepatu New Balance 550', 'qty': 1, 'harga': 1700000},
      {'nama': 'Sepatu Converse Chuck Taylor', 'qty': 1, 'harga': 900000},
      {'nama': 'Sepatu Nike Air Force 1', 'qty': 1, 'harga': 1600000},
    ],
    'total': 7500000,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Struk Pembelian'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            /// PREVIEW STRUK
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('No Struk: ${strukData['noStruk']}'),
                    Text('Tanggal: ${strukData['tanggal']}'),
                    const Divider(),

                    ...strukData['items'].map((item) {
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '${item['nama']} x${item['qty']}',
                            ),
                          ),
                          Text(
                            'Rp ${item['harga'] * item['qty']}',
                          ),
                        ],
                      );
                    }).toList(),

                    const Divider(),

                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        'Total: Rp ${strukData['total']}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            /// DOWNLOAD BUTTON
            Obx(() {
              return reportController.isLoading.value
                  ? const CircularProgressIndicator()
                  : SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.download),
                        label: const Text('Unduh PDF'),
                        onPressed: () {
                          reportController.generateAndSavePdf(
                            strukData,
                            'struk_${strukData['noStruk']}',
                          );
                        },
                      ),
                    );
            }),
          ],
        ),
      ),
    );
  }
}
