import 'package:duan_thi/model/product.dart'; // sửa: model, không phải api

class CartStore {
  static final List<ProductModel> items = [];

  static void add(ProductModel product) {
    if (!items.any((p) => p.id == product.id)) {
      items.add(product);
    }
  }

  static void remove(ProductModel product) {
    items.removeWhere((p) => p.id == product.id);
  }

  static double totalPrice() {
    double total = 0;
    for (final p in items) {
      total += p.price * (1 - p.discountPercentage / 100);
    }
    return total;
  }

  static bool contains(int id) {
    return items.any((p) => p.id == id);
  }
}
