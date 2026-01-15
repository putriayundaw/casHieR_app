
import 'package:cashier_app/product/models/product_models.dart';
import 'package:cashier_app/utils/constans/colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/get_navigation/src/snackbar/snackbar.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProductController extends GetxController {
  var productList = <Product>[].obs;
  var isLoading = false.obs;
  var errorMessage = ''.obs;

  final SupabaseClient supabase = Supabase.instance.client;

  @override
  void onInit() {
    super.onInit();
    fetchProducts();
  }

  // Fetch data produk dari Supabase
  Future<void> fetchProducts() async {
    try {
      isLoading(true);
      errorMessage('');

      final response = await supabase
          .from('produk')
          .select()
          .order('ProdukID', ascending: true);

      if (response != null && response.isNotEmpty) {
        List<Product> products = [];
        for (var productData in response) {
          products.add(Product.fromMap(productData));
        }
        productList.value = products;
      } else {
        productList.value = []; // Kosongkan jika tidak ada data
      }
    } catch (e) {
      print('Error fetching products: $e');
      errorMessage('Gagal mengambil data produk');
      Get.snackbar(
        'Error',
        'Gagal mengambil data produk',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading(false);
    }
  }

  // Menambahkan produk ke Supabase
  Future<bool> addProduct(Product product) async {
    try {
      isLoading(true);
      errorMessage('');

      final response = await supabase
          .from('produk')
          .insert({
            'NamaProduk': product.namaProduk,
            'Harga': product.harga,
            'Stok': product.stok,
            'Kategori': product.kategori,
            'ImageURL': product.imageURL,
          })
          .select()
          .single();

      if (response != null) {
        final newProduct = Product.fromMap(response);
        productList.add(newProduct);
        
        Get.snackbar(
          'Sukses',
          'Produk berhasil ditambahkan',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        return true;
      }
      return false;
    } catch (e) {
      print('Error adding product: $e');
      errorMessage('Gagal menambahkan produk');
      Get.snackbar(
        'Error',
        'Gagal menambahkan produk',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    } finally {
      isLoading(false);
    }
  }

  // Update produk di Supabase
  Future<bool> updateProduct(Product product) async {
    try {
      isLoading(true);
      errorMessage('');

      final response = await supabase
          .from('produk')
          .update({
            'NamaProduk': product.namaProduk,
            'Harga': product.harga,
            'Stok': product.stok,
            'Kategori': product.kategori,
            'ImageURL': product.imageURL,
          })
          .eq('ProdukID', product.produkID)
          .select()
          .single();

      if (response != null) {
        final updatedProduct = Product.fromMap(response);
        final index = productList.indexWhere((p) => p.produkID == product.produkID);
        if (index != -1) {
          productList[index] = updatedProduct;
          
          Get.snackbar(
            'Sukses',
            'Produk berhasil diperbarui',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );
          return true;
        }
      }
      return false;
    } catch (e) {
      print('Error updating product: $e');
      errorMessage('Gagal memperbarui produk');
      Get.snackbar(
        'Error',
        'Gagal memperbarui produk',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    } finally {
      isLoading(false);
    }
  }

  // Menghapus produk dari Supabase
  Future<bool> deleteProduct(int productId) async {
    try {
      isLoading(true);
      errorMessage('');

      await supabase
          .from('produk')
          .delete()
          .eq('ProdukID', productId);

      productList.removeWhere((product) => product.produkID == productId);
      
      Get.snackbar(
        'Sukses',
        'Produk berhasil dihapus',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.Blue,
        colorText: Colors.white,
      );
      return true;
    } catch (e) {
      print('Error deleting product: $e');
      errorMessage('Gagal menghapus produk');
      Get.snackbar(
        'Error',
        'Gagal menghapus produk',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    } finally {
      isLoading(false);
    }
  }
}