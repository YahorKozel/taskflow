import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/quote.dart';

final dioProv = Provider<Dio>((ref) {
  return Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  ));
});

final apiProv = Provider<ApiService>((ref) {
  return ApiService(ref.read(dioProv));
});

class ApiService {
  final Dio _dio;
  static const _quoteUrl = 'https://zenquotes.io/api/random';

  ApiService(this._dio);

  Future<Quote> fetchQuote() async {
    try {
      final res = await _dio.get(_quoteUrl);
      if (res.statusCode == 200 && res.data is List && res.data.isNotEmpty) {
        return Quote.fromJson(res.data[0]);
      }
      throw Exception('Invalid response');
    } on DioException catch (e) {
      throw Exception('Network error: ${e.message}');
    }
  }
}
