class Product {
  final int produkID;
  final String namaProduk;
  final double harga;
  final int stok;
  final String kategori;
  final String imageURL;

  Product({
    required this.produkID,
    required this.namaProduk,
    required this.harga,
    required this.stok,
    required this.kategori,
    required this.imageURL,
  });

  // ================= FROM MAP (SUPABASE) =================
  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      produkID: map['ProdukID'],
      namaProduk: map['NamaProduk'],
      harga: (map['Harga'] as num).toDouble(),
      stok: map['Stok'],
      kategori: map['Kategori'],
      imageURL: map['ImageURL'] ?? '',
    );
  }

  // ================= COPY WITH =================
  Product copyWith({
    int? produkID,
    String? namaProduk,
    double? harga,
    int? stok,
    String? kategori,
    String? imageURL,
  }) {
    return Product(
      produkID: produkID ?? this.produkID,
      namaProduk: namaProduk ?? this.namaProduk,
      harga: harga ?? this.harga,
      stok: stok ?? this.stok,
      kategori: kategori ?? this.kategori,
      imageURL: imageURL ?? this.imageURL,
    );
  }
}
