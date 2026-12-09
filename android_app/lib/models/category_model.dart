class CategoryModel {
  final int id;
  final String name;
  final int userId;

  CategoryModel({required this.id, required this.name, required this.userId});

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'],
      name: json['name'],
      userId: json['userId'] ?? json['user_id'],
    );
  }
}