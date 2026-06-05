import '../entities/category.dart';

abstract class CategoryRepository {
  Future<List<Category>> getCategories(int userId);
  Future<Category> createCategory(Category category);
}
