import 'package:dio/dio.dart';

class DioClient {
  static final DioClient _instance = DioClient._internal();
  factory DioClient() => _instance;

  late final Dio dio;
  String? _token;

  DioClient._internal() {
    dio = Dio(
      BaseOptions(
        baseUrl: 'https://dummyjson.com',
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        contentType: 'application/json',
        responseType: ResponseType.json,
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (_token != null) {
            options.headers['Authorization'] = 'Bearer $_token';
          }
          // ignore: avoid_print
          print('[Dio ➡️] ${options.method} ${options.path}');
          return handler.next(options);
        },
        onResponse: (response, handler) {
          // ignore: avoid_print
          print(
            '[Dio ✅] ${response.statusCode} ${response.requestOptions.path}',
          );
          return handler.next(response);
        },
        onError: (DioException e, handler) {
          // ignore: avoid_print
          print('[Dio ❌] ${e.response?.statusCode} ${e.requestOptions.path}');
          return handler.next(e);
        },
      ),
    );
  }

  void setToken(String token) => _token = token;
  void clearToken() => _token = null;

  /// Trích thông điệp lỗi từ DioException
  static String parseError(DioException e) {
    try {
      final data = e.response?.data;
      if (data is Map && data['message'] != null) {
        return data['message'].toString();
      }
    } catch (_) {}
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Kết nối quá thời gian, vui lòng thử lại.';
      case DioExceptionType.connectionError:
        return 'Không có kết nối mạng.';
      default:
        return e.message ?? 'Đã có lỗi xảy ra.';
    }
  }
}
