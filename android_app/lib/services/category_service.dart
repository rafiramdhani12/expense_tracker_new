import 'package:dio/dio.dart';
import 'package:android_app/helper/dio.dart';
import 'package:android_app/models/category_model.dart';

class CategoryService {
  static Future<List<CategoryModel>> getCategories(int userId) async {
    try {
      // Catatan: Jika di CategoriesController NestJS pakai query (?userId=$userId),
      // ubah menjadi api.get('/categories', queryParameters: {'userId': userId})
      final response = await api.get('/categories/user/$userId');

      if (response.statusCode == 200) {
        final dynamic rawData = response.data is List
            ? response.data
            : (response.data['data'] ?? []);

        return (rawData as List)
            .map((json) => CategoryModel.fromJson(json))
            .toList();
      }
      return [];
    } on DioException catch (e) {
      throw Exception(
        e.response?.data['message'] ?? 'Gagal mengambil kategori',
      );
    }
  }

  static Future<CategoryModel> createCategory(String name, int userId) async {
    try {
      final response = await api.post('/categories', data: {
        'name': name,
        'user_id': userId, // Sesuai nama kolom snake_case di Drizzle schema
      });

      if (response.statusCode == 200 || response.statusCode == 201) {
        dynamic rawData = response.data;

        if (rawData is Map && rawData.containsKey('data')) {
          rawData = rawData['data'];
        }
        if (rawData is List && rawData.isNotEmpty) {
          rawData = rawData.first;
        }

        return CategoryModel.fromJson(rawData as Map<String, dynamic>);
      }
      throw Exception('Gagal membuat kategori');
    } on DioException catch (e) {
      throw Exception(
        e.response?.data['message'] ?? 'Gagal membuat kategori',
      );
    }
  }

  static Future<void> updateCategory(int id, String name) async {
    try {
      await api.patch('/categories/$id', data: {'name': name});
    } on DioException catch (e) {
      throw Exception(
        e.response?.data['message'] ?? 'Gagal update kategori',
      );
    }
  }

  static Future<void> deleteCategory(int id) async {
    try {
      await api.delete('/categories/$id');
    } on DioException catch (e) {
      throw Exception(
        e.response?.data['message'] ?? 'Gagal menghapus kategori',
      );
    }
  }
}