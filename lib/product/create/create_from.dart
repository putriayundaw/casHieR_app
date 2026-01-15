import 'dart:io';
import 'package:cashier_app/product/product_screen.dart';
import 'package:flutter/material.dart';
import 'package:cashier_app/controller/product_controller.dart';
import 'package:cashier_app/product/models/product_models.dart';
import 'package:cashier_app/utils/constans/colors.dart';
import 'package:cashier_app/utils/constans/size.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class CreateProduct extends StatefulWidget {
  const CreateProduct({super.key});

  @override
  State<CreateProduct> createState() => _CreateProductState();
}

class _CreateProductState extends State<CreateProduct> {
  final ProductController _productController = Get.find<ProductController>();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _productNameController = TextEditingController();
  final TextEditingController _stockController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();

  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  /// ✅ KATEGORI SEPATU
  final List<String> shoeCategories = [
    'Sneakers',
    'Sepatu Lari',
    'Sepatu Futsal',
    'Sepatu Bola',
    'Sepatu Formal',
    'Sepatu Wanita',
    'Sepatu Anak',
    'Sandal',
  ];

  String? selectedCategory;

  @override
  void dispose() {
    _productNameController.dispose();
    _stockController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  /// PICK IMAGE
  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
      });
    }
  }

  /// SUBMIT FORM
  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final String productName = _productNameController.text.trim();
      final int stock = int.parse(_stockController.text);
      final double price = double.parse(_priceController.text);
      final String category = selectedCategory!;

      Product newProduct = Product(
        produkID: 0,
        namaProduk: productName,
        harga: price,
        stok: stock,
        kategori: category,
        imageURL: _selectedImage != null ? _selectedImage!.path : '',
      );

      bool success = await _productController.addProduct(newProduct);

      if (success) {
        Get.offAll(() => const ProductScreen());
      }
    } catch (e) {
      Get.snackbar("Error", "Gagal menambahkan produk");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Create Product',
          style: TextStyle(
            color: AppColors.Blue,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              /// IMAGE PICKER
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  width: 160,
                  height: 160,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                    color: Colors.grey.shade100,
                    image: _selectedImage != null
                        ? DecorationImage(
                            image: FileImage(_selectedImage!),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: _selectedImage == null
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(Icons.add_photo_alternate, size: 40, color: Colors.grey),
                            SizedBox(height: 8),
                            Text('Add Image', style: TextStyle(color: Colors.grey)),
                          ],
                        )
                      : null,
                ),
              ),

              const SizedBox(height: 40),

              /// PRODUCT NAME
              TextFormField(
                controller: _productNameController,
                decoration: _inputDecoration('Product Name', Icons.shopping_cart),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Nama produk wajib diisi' : null,
              ),

              const SizedBox(height: 20),

              /// STOCK
              TextFormField(
                controller: _stockController,
                keyboardType: TextInputType.number,
                decoration: _inputDecoration('Stock', Icons.inventory_2),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Stok wajib diisi';
                  if (int.tryParse(value) == null || int.parse(value) <= 0) {
                    return 'Stok harus angka > 0';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              /// PRICE
              TextFormField(
                controller: _priceController,
                keyboardType: TextInputType.number,
                decoration: _inputDecoration('Price', Icons.attach_money),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Harga wajib diisi';
                  if (double.tryParse(value) == null || double.parse(value) <= 0) {
                    return 'Harga harus angka > 0';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              /// CATEGORY DROPDOWN
              DropdownButtonFormField<String>(
                value: selectedCategory,
                decoration: _inputDecoration('Category', Icons.category),
                items: shoeCategories
                    .map(
                      (cat) => DropdownMenuItem(
                        value: cat,
                        child: Text(cat),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    selectedCategory = value;
                  });
                },
                validator: (value) =>
                    value == null ? 'Kategori harus dipilih' : null,
              ),

              const SizedBox(height: 40),

              /// SUBMIT BUTTON
              Obx(() {
                return _productController.isLoading.value
                    ? const CircularProgressIndicator()
                    : SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _submitForm,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.Blue,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Create Product',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      );
              }),
            ],
          ),
        ),
      ),
    );
  }

  /// INPUT DECORATION
  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, size: Sizes.iconMd),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Sizes.inputFieldRadius),
      ),
    );
  }
}
