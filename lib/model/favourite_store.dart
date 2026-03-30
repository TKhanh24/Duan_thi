import 'package:duan_thi/model/product.dart'; // sửa: model, không phải api

class FavoriteStore {
  static final List<ProductModel> favorites = [];

  static bool isFavorite(int id) {
    return favorites.any((p) => p.id == id);
  }

  static bool toggle(ProductModel product) {
    final index = favorites.indexWhere((p) => p.id == product.id);
    if (index >= 0) {
      favorites.removeAt(index);
      return false;
    } else {
      favorites.add(product);
      return true;
    }
  }
}
