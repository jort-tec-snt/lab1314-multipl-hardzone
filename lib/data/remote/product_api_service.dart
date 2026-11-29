import 'package:dio/dio.dart';

import '../../core/constants.dart';
import '../../domain/entities/product.dart';

/// Error de red con un mensaje listo para mostrar al usuario.
class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Consume la API REST de DummyJSON (peticiones GET que devuelven JSON).
class ProductApiService {
  ProductApiService([Dio? dio])
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: ApiConstants.baseUrl,
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 10),
            ),
          );

  final Dio _dio;

  Future<List<Product>> fetchCatalog() async {
    try {
      // Las categorías se piden en paralelo.
      final lists = await Future.wait(
        ApiConstants.categories.map(_fetchCategory),
      );
      return lists.expand((list) => list).toList();
    } on DioException catch (e) {
      throw ApiException(_describe(e));
    }
  }

  Future<List<Product>> _fetchCategory(String category) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/products/category/$category',
      queryParameters: {'limit': 0},
    );
    final items = response.data?['products'] as List<dynamic>? ?? [];
    return items
        .map((json) => productFromJson(json as Map<String, dynamic>))
        .toList();
  }

  String _describe(DioException e) {
    return switch (e.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.receiveTimeout => 'La API tardó demasiado en responder.',
      DioExceptionType.connectionError => 'Sin conexión a Internet.',
      DioExceptionType.badResponse =>
        'La API respondió con error ${e.response?.statusCode}.',
      _ => 'No se pudo consultar la API.',
    };
  }
}

/// Convierte el JSON de la API en la entidad del dominio.
Product productFromJson(Map<String, dynamic> json) {
  return Product(
    apiId: json['id'] as int,
    title: json['title'] as String,
    description: json['description'] as String? ?? '',
    brand: json['brand'] as String? ?? 'Genérico',
    category: json['category'] as String,
    price: (json['price'] as num).toDouble(),
    stock: json['stock'] as int? ?? 0,
    rating: (json['rating'] as num?)?.toDouble() ?? 0,
    imageUrl: json['thumbnail'] as String? ?? '',
  );
}
