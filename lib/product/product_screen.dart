import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:cashier_app/controller/product_controller.dart';
import 'package:cashier_app/product/create/create_from.dart';
import 'package:cashier_app/product/update/update_form.dart';
import 'package:cashier_app/utils/constans/colors.dart';
import 'package:get/get.dart';

class ProductScreen extends StatelessWidget {
  const ProductScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ProductController productController = Get.put(ProductController());

    return Scaffold(
      appBar: AppBar(
        title: const Align(
          alignment: Alignment.center,
          child: Text(
            'Product',
            style: TextStyle(
              color: AppColors.Blue,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
      body: Obx(() {
        if (productController.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        return Column(
          children: [
            // Daftar produk
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: productController.productList.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.inventory_2_outlined,
                              size: 80,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 20),
                            Text(
                              'Belum ada produk',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: productController.productList.length,
                        itemBuilder: (context, index) {
                          var product = productController.productList[index];
                          return Card(
                            elevation: 2,
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(16),
                              leading: Container(
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  color: Colors.grey.shade200,
                                ),
                                child: product.imageURL.isEmpty
                                    ? const Icon(
                                        Icons.shopping_bag,
                                        color: Colors.grey,
                                      )
                                    : product.imageURL.startsWith('http')
                                    ? CachedNetworkImage(
                                        imageUrl: product.imageURL,
                                        fit: BoxFit.cover,
                                        errorWidget: (c, u, e) =>
                                            const Icon(Icons.broken_image),
                                      )
                                    : Image.file(
                                        File(product.imageURL),
                                        fit: BoxFit.cover,
                                      ),
                              ),

                              title: Text(
                                product.namaProduk,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 4),
                                  Text(
                                    'Rp ${product.harga.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')} ',
                                    style: TextStyle(
                                      color: AppColors.Blue,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: product.stok > 10
                                              ? Colors.green.shade50
                                              : Colors.orange.shade50,
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                          border: Border.all(
                                            color: product.stok > 10
                                                ? Colors.green.shade200
                                                : Colors.orange.shade200,
                                          ),
                                        ),
                                        child: Text(
                                          'Stok: ${product.stok}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: product.stok > 10
                                                ? Colors.green.shade700
                                                : Colors.orange.shade700,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Flexible(
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.blue.shade50,
                                            borderRadius: BorderRadius.circular(
                                              4,
                                            ),
                                            border: Border.all(
                                              color: Colors.blue.shade200,
                                            ),
                                          ),
                                          child: Text(
                                            product.kategori,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.blue.shade700,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit, size: 20),
                                    color: AppColors.Blue,
                                    onPressed: () {
                                      // Navigasi ke EditProduct dengan data produk
                                      Get.to(
                                        () =>
                                            EditProduct(productToEdit: product),
                                      );
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, size: 20),
                                    color: Colors.red.shade400,
                                    onPressed: () {
                                      Get.defaultDialog(
                                        title:
                                            "Please ensure you have checked this product before deleting it.",
                                        middleText:
                                            "This action cannot be undone.",
                                        titleStyle: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black,
                                        ),
                                        middleTextStyle: TextStyle(
                                          fontSize: 14,
                                          color: Colors.black.withOpacity(0.7),
                                        ),
                                        contentPadding: EdgeInsets.symmetric(
                                          horizontal: 20,
                                          vertical: 15,
                                        ),
                                        radius: 12,
                                        barrierDismissible:
                                            false, // Disable tapping outside to close the dialog
                                        actions: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              // Cancel Button
                                              Container(
                                                width: 120,
                                                height: 50,
                                                child: ElevatedButton(
                                                  onPressed: () => Get.back(),
                                                  style: ElevatedButton.styleFrom(
                                                    backgroundColor: Colors
                                                        .grey
                                                        .shade300, // Gray color for cancel
                                                    foregroundColor: Colors
                                                        .black, // Black text color
                                                    shape: RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            12,
                                                          ),
                                                    ),
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                          vertical: 12,
                                                        ),
                                                  ),
                                                  child: Text(
                                                    'Cancel',
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(
                                                width: 20,
                                              ), // Space between Cancel and Delete button
                                              // Delete Button
                                              Container(
                                                width: 120,
                                                height: 50,
                                                child: ElevatedButton(
                                                  onPressed: () {
                                                    productController
                                                        .deleteProduct(
                                                          product.produkID,
                                                        );
                                                    Get.back();
                                                  },
                                                  style: ElevatedButton.styleFrom(
                                                    backgroundColor: Colors
                                                        .red
                                                        .shade400, // Red color for delete
                                                    foregroundColor: Colors
                                                        .white, // White text color
                                                    shape: RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            12,
                                                          ),
                                                    ),
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                          vertical: 12,
                                                        ),
                                                  ),
                                                  child: Text(
                                                    'Delete',
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ),

            // Tombol Proses untuk tambah produk
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: SizedBox(
                width: double.infinity, // Menjamin tombol mengisi seluruh lebar
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    Get.to(() => const CreateProduct());
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.Blue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 3,
                  ),
                  child: const Text(
                    'Create New Product',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}
