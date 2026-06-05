import '../../domain/entities/category.dart';

class CategoryModel extends Category {
  CategoryModel({
    super.id,
    required super.userId,
    required super.name,
    required super.colorCode,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'],
      userId: json['userId'] ?? 0,
      name: json['name'] ?? '',
      colorCode: json['colorCode'] ?? '#FFFFFF',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'colorCode': colorCode,
    };
  }
}
