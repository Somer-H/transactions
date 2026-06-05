import 'package:flutter/material.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/category.dart';
import '../../domain/repositories/category_repository.dart';

enum CategoryStatus { initial, loading, success, error }

class CategoryProvider extends ChangeNotifier {
  final CategoryRepository repository;

  CategoryProvider({required this.repository});

  List<Category> _categories = [];
  CategoryStatus _status = CategoryStatus.initial;
  String? _errorMessage;

  List<Category> get categories => _categories;
  CategoryStatus get status => _status;
  String? get errorMessage => _errorMessage;

  Future<void> fetchCategories(int userId) async {
    _status = CategoryStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _categories = await repository.getCategories(userId);
      _status = CategoryStatus.success;
    } on Failure catch (e) {
      _errorMessage = e.message;
      _status = CategoryStatus.error;
    } catch (e) {
      _errorMessage = e.toString();
      _status = CategoryStatus.error;
    } finally {
      notifyListeners();
    }
  }

  Future<void> saveCategory({
    required int userId,
    required String name,
    required String colorCode,
  }) async {
    _status = CategoryStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final category = Category(userId: userId, name: name, colorCode: colorCode);
      final newCategory = await repository.createCategory(category);
      _categories.add(newCategory);
      _status = CategoryStatus.success;
    } on Failure catch (e) {
      _errorMessage = e.message;
      _status = CategoryStatus.error;
    } catch (e) {
      _errorMessage = e.toString();
      _status = CategoryStatus.error;
    } finally {
      notifyListeners();
    }
  }
}
