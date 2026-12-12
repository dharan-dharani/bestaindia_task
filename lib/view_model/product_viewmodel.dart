import 'package:flutter/foundation.dart';

import '../services/product_service.dart';
import '../model/product_model.dart';

class ProductViewModel extends ChangeNotifier {
  final ProductService _productService = ProductService();

  List<ProductModel> _products = [];
  ProductModel? _selectedProduct;
  bool _isLoading = false;
  bool _isDetailLoading = false;
  String? _error;
  String? _detailError;

  List<ProductModel> get products => _products;
  ProductModel? get selectedProduct => _selectedProduct;
  bool get isLoading => _isLoading;
  bool get isDetailLoading => _isDetailLoading;
  String? get error => _error;
  String? get detailError => _detailError;

  Future<void> fetchProducts() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _products = await _productService.fetchProducts();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchProductById(int id) async {
    _isDetailLoading = true;
    _detailError = null;
    _selectedProduct = null;
    notifyListeners();

    try {
      _selectedProduct = await _productService.fetchProductById(id);
    } catch (e) {
      _detailError = e.toString();
    } finally {
      _isDetailLoading = false;
      notifyListeners();
    }
  }

  void clearDetail() {
    _selectedProduct = null;
    _detailError = null;
    notifyListeners();
  }
}
