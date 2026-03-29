import 'package:dio/dio.dart';
import 'dio_client.dart';

class ProductService {
  final _dio = DioClient().dio;

  Future<List<Map<String, dynamic>>> getProducts({
    int limit = 20,
    int skip = 0,
  }) async {
    try {
      final response = await _dio.get(
        '/products',
        queryParameters: {'limit': limit, 'skip': skip},
      );
      final data = response.data as Map<String, dynamic>;
      return List<Map<String, dynamic>>.from(data['products']);
    } on DioException catch (e) {
      throw Exception(DioClient.parseError(e));
    }
  }

  Future<Map<String, dynamic>> getProductById(int id) async {
    try {
      final response = await _dio.get('/products/$id');
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw Exception(DioClient.parseError(e));
    }
  }

  Future<List<Map<String, dynamic>>> searchProducts(String query) async {
    try {
      final response = await _dio.get(
        '/products/search',
        queryParameters: {'q': query},
      );
      final data = response.data as Map<String, dynamic>;
      return List<Map<String, dynamic>>.from(data['products']);
    } on DioException catch (e) {
      throw Exception(DioClient.parseError(e));
    }
  }
}
