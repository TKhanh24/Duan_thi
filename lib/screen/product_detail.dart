import 'package:flutter/material.dart';
import 'package:duan_thi/model/cart_store.dart';
import 'package:duan_thi/model/favourite_store.dart';
import 'package:duan_thi/model/product.dart';

class ProductDetailScreen extends StatefulWidget {
  final Map<String, dynamic> product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final title = p['title'] ?? '';
    final description = p['description'] ?? '';
    final price = (p['price'] as num?)?.toDouble() ?? 0.0;
    final brand = p['brand'] ?? '';
    final category = p['category'] ?? '';
    final rating = (p['rating'] as num?)?.toDouble() ?? 0.0;
    final stock = (p['stock'] as num?)?.toInt() ?? 0;
    final discountPercentage =
        (p['discountPercentage'] as num?)?.toDouble() ?? 0.0;
    final images = List<String>.from(p['images'] ?? []);
    final thumbnail = p['thumbnail'] as String?;
    final id = (p['id'] as num?)?.toInt() ?? 0;
    final discountedPrice = price * (1 - discountPercentage / 100);

    final allImages = [
      if (thumbnail != null && !images.contains(thumbnail)) thumbnail,
      ...images,
    ];

    final isFav = FavoriteStore.isFavorite(id);
    final inCart = CartStore.contains(id);

    final productModel = ProductModel(
      id: id,
      title: title,
      description: description,
      price: price,
      thumbnail: thumbnail ?? '',
      rating: rating,
      discountPercentage: discountPercentage,
      stock: stock,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(title, overflow: TextOverflow.ellipsis),
        backgroundColor: Colors.teal.shade100,
        actions: [
          IconButton(
            icon: Icon(
              isFav ? Icons.favorite : Icons.favorite_border,
              color: isFav ? Colors.red : Colors.grey,
            ),
            onPressed: () => setState(() {
              FavoriteStore.toggle(productModel);
            }),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (allImages.isNotEmpty)
              SizedBox(
                height: 220,
                child: PageView.builder(
                  itemCount: allImages.length,
                  itemBuilder: (_, i) => Image.network(
                    allImages[i],
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Center(
                      child: Icon(Icons.image_not_supported, size: 60),
                    ),
                  ),
                ),
              ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (category.isNotEmpty)
                    Chip(
                      label: Text(
                        category,
                        style: const TextStyle(fontSize: 12),
                      ),
                      backgroundColor: Colors.teal.shade50,
                      side: BorderSide.none,
                      padding: EdgeInsets.zero,
                    ),

                  const SizedBox(height: 8),

                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  if (brand.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Thương hiệu: $brand',
                      style: const TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                  ],

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Text(
                        '\$${discountedPrice.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: Colors.orange,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (discountPercentage > 0) ...[
                        const SizedBox(width: 8),
                        Text(
                          '\$${price.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 15,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '-${discountPercentage.toStringAsFixed(0)}%',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      ...List.generate(
                        5,
                        (i) => Icon(
                          i < rating.floor()
                              ? Icons.star
                              : i < rating
                              ? Icons.star_half
                              : Icons.star_border,
                          color: Colors.amber,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        rating.toStringAsFixed(1),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 16),
                      Icon(
                        Icons.inventory_2_outlined,
                        size: 18,
                        color: stock < 10 ? Colors.red : Colors.teal,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Còn lại: $stock',
                        style: TextStyle(
                          color: stock < 10 ? Colors.red : Colors.grey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),

                  const Divider(height: 28),

                  const Text(
                    'Mô tả sản phẩm',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    description,
                    style: const TextStyle(color: Colors.grey, height: 1.5),
                  ),

                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => setState(() {
                        if (inCart) {
                          CartStore.remove(productModel);
                        } else {
                          CartStore.add(productModel);
                        }
                      }),
                      icon: Icon(
                        inCart
                            ? Icons.remove_shopping_cart_outlined
                            : Icons.shopping_cart_outlined,
                      ),
                      label: Text(
                        inCart ? 'Xóa khỏi giỏ hàng' : 'Thêm vào giỏ hàng',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: inCart ? Colors.grey : Colors.teal,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
