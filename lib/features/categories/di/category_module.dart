import '../../../../core/network/http_client.dart';
import '../data/repositories/category_repository_impl.dart';
import '../domain/repositories/category_repository.dart';

class CategoryModule {
  late final CategoryRepository categoryRepository;

  CategoryModule({required HttpClient httpClient}) {
    _initDependencies(httpClient);
  }

  void _initDependencies(HttpClient httpClient) {
    categoryRepository = CategoryRepositoryImpl(httpClient: httpClient);
  }
}
