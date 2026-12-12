import 'dart:convert';

import 'package:dio/dio.dart';

import '../model/product_model.dart';

class ProductService {
  static const String baseUrl = 'https://dummyjson.com/products';

  final Dio _dio = Dio();

  Future<List<ProductModel>> fetchProducts() async {
    final response = await _dio.get(baseUrl);

    if (response.statusCode == 200) {
      final data = response.data as Map<String, dynamic>;
      final responseModel = ProductResponse.fromJson(data);
      return responseModel.products;
    } else {
      throw Exception('Failed to load products: ${response.statusCode}');
    }
  }

  Future<ProductModel> fetchProductById(int id) async {
    final response = await _dio.get('$baseUrl/$id');

    if (response.statusCode == 200) {
      final data = response.data as Map<String, dynamic>;
      return ProductModel.fromJson(data);
    } else {
      throw Exception('Failed to load product: ${response.statusCode}');
    }
  }
}
