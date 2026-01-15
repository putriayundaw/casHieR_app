import 'dart:io';
import 'package:cashier_app/screen/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:cashier_app/controller/product_controller.dart';
import 'package:cashier_app/product/models/product_models.dart';
import 'package:cashier_app/utils/constans/colors.dart';
import 'package:cashier_app/utils/constans/size.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cashier_app/product/product_screen.dart';

class EditProduct extends StatefulWidget {
  final Product productToEdit;

  const EditProduct({super.key, required this.productToEdit});

  @override
  _EditProductState createState() => _EditProductState();
}

class _EditProductState extends State<EditProduct> {
  final ProductController _productController = Get.find<ProductController>();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late TextEditingController _productNameController;
  late TextEditingController _stockController;
  late TextEditingController _priceController;
  late TextEditingController _categoryController;

  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();
  String _imageUrl = '';

  @override
  void initState() {
    super.initState();

    // Initialize controllers with the data of the product to be edited
    _productNameController = TextEditingController(text: widget.productToEdit.namaProduk);
    _stockController = TextEditingController(text: widget.productToEdit.stok.toString());
    _priceController = TextEditingController(text: widget.productToEdit.harga.toStringAsFixed(0));
    _categoryController = TextEditingController(text: widget.productToEdit.kategori);
    _imageUrl = widget.productToEdit.imageURL;
  }

  @override
  void dispose() {
    _productNameController.dispose();
    _stockController.dispose();
    _priceController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
      });
    }
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      try {
        String productName = _productNameController.text.trim();
        int stock = int.tryParse(_stockController.text) ?? 0;
        double price = double.tryParse(_priceController.text) ?? 0.0;
        String category = _categoryController.text.trim();

        // Validation
        if (productName.isEmpty) {
          Get.snackbar("Error", "Nama produk tidak boleh kosong");
          return;
        }

        if (stock <= 0) {
          Get.snackbar("Error", "Stok harus lebih dari 0");
          return;
        }

        if (price <= 0) {
          Get.snackbar("Error", "Harga harus lebih dari 0");
          return;
        }

        if (category.isEmpty) {
          Get.snackbar("Error", "Kategori tidak boleh kosong");
          return;
        }

        // Create a new Product object with the same ID (for update)
        Product updatedProduct = Product(
          produkID: widget.productToEdit.produkID, // Use the same ID
          namaProduk: productName,
          harga: price,
          stok: stock,
          kategori: category,
          imageURL: _selectedImage != null ? _selectedImage!.path : _imageUrl,
        );

        // Call the updateProduct method from the controller
        bool success = await _productController.updateProduct(updatedProduct);

        if (success) {
          // Navigate back to ProductScreen after update
     Get.offAll(() => const HomeScreen());



        }
      } catch (e) {
        print("Error submitting form: $e");
        Get.snackbar("Error", "Terjadi kesalahan saat mengupdate produk");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
        title: Align(
          alignment: Alignment.center,
          child: Text(
            'Edit Produk',
            style: TextStyle(
              color: AppColors.Blue,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Image upload section
                Center(
                  child: Column(
                    children: [
                      GestureDetector(
                        onTap: _pickImage,
                        child: Container(
                          width: 160,
                          height: 160,
                          decoration: BoxDecoration(
  border: Border.all(color: Colors.grey.shade300),
  borderRadius: BorderRadius.circular(12),
  color: Colors.grey.shade100,
  image: _selectedImage != null
      ? DecorationImage(
          image: FileImage(_selectedImage!),
          fit: BoxFit.cover,
        )
      : _imageUrl.isNotEmpty
          ? DecorationImage(
              image: _imageUrl.startsWith('http')
                  ? NetworkImage(_imageUrl)
                  : FileImage(File(_imageUrl)) as ImageProvider,
              fit: BoxFit.cover,
            )
          : null,
),

                          child: _selectedImage == null && _imageUrl.isEmpty
                              ? Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.add_photo_alternate,
                                      size: 40,
                                      color: Colors.grey.shade400,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Add Image',
                                      style: TextStyle(
                                        color: Colors.grey.shade500,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
                const SizedBox(height: 50),

                // Product Name Field
                Container(
                  width: 370,
                  child: TextFormField(
                    controller: _productNameController,
                    decoration: InputDecoration(
                      labelText: 'Product Name',
                      prefixIcon: Icon(
                        Icons.shopping_cart,
                        size: Sizes.iconMd,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          Sizes.inputFieldRadius,
                        ),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Nama produk harus diisi';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(height: 20),

                // Stock Field
                Container(
                  width: 370,
                  child: TextFormField(
                    controller: _stockController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Stock',
                      prefixIcon: Icon(
                        Icons.inventory_2,
                        size: Sizes.iconMd,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          Sizes.inputFieldRadius,
                        ),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Stok harus diisi';
                      }
                      if (int.tryParse(value) == null) {
                        return 'Stok harus berupa angka';
                      }
                      if (int.parse(value) <= 0) {
                        return 'Stok harus lebih dari 0';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(height: 20),

                // Price Field
                Container(
                  width: 370,
                  child: TextFormField(
                    controller: _priceController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Price',
                      prefixIcon: Icon(
                        Icons.attach_money,
                        size: Sizes.iconMd,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          Sizes.inputFieldRadius,
                        ),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Harga harus diisi';
                      }
                      if (double.tryParse(value) == null) {
                        return 'Harga harus berupa angka';
                      }
                      if (double.parse(value) <= 0) {
                        return 'Harga harus lebih dari 0';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(height: 20),

                // Category Field
                Container(
                  width: 370,
                  child: TextFormField(
                    controller: _categoryController,
                    decoration: InputDecoration(
                      labelText: 'Category',
                      prefixIcon: Icon(
                        Icons.category,
                        size: Sizes.iconMd,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          Sizes.inputFieldRadius,
                        ),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Kategori harus diisi';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(height: 40),

                // Update Button
                Obx(() {
                  return _productController.isLoading.value
                      ? const Center(child: CircularProgressIndicator())
                      : SizedBox(
                          width: 400,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _submitForm, // Call _submitForm when pressed
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.Blue,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 3,
                              minimumSize: const Size(370, 50),
                              padding: const EdgeInsets.symmetric(
                                vertical: 15,
                                horizontal: 50,
                              ),
                            ),
                            child: const Text(
                              'Update Product',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
