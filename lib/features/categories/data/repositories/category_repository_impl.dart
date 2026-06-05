import '../../../../core/error/failures.dart';
import '../../../../core/network/http_client.dart';
import '../../domain/entities/category.dart';
import '../../domain/repositories/category_repository.dart';
import '../models/category_model.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  final HttpClient httpClient;

  CategoryRepositoryImpl({required this.httpClient});

  @override
  Future<List<Category>> getCategories(int userId) async {
    final response = await httpClient.get('/categories/user/$userId');
    
    if (response is List) {
      return response.map((json) => CategoryModel.fromJson(json)).toList();
    }
    return [];
  }

  @override
  Future<Category> createCategory(Category category) async {
    final model = CategoryModel(
      userId: category.userId,
      name: category.name,
      colorCode: category.colorCode,
    );
    
    final response = await httpClient.post('/categories', body: model.toJson());
    if (response is Map<String, dynamic>) {
      return CategoryModel.fromJson(response);
    }
    throw ServerFailure('Respuesta inválida al crear categoría');
  }
}
