import 'package:dio/dio.dart';
import 'package:android_app/helper/dio.dart';
import 'package:android_app/models/expense_model.dart';

class ExpenseService {
  // Ambil semua pengeluaran milik user tertentu
  static Future<List<ExpenseModel>> getExpenses(int userId) async {
    try {
      // Menggunakan query parameter: GET /expenses?user_id=1
      final response = await api.get(
        '/expenses',
        queryParameters: {'user_id': userId},
      );

      if (response.statusCode == 200) {
        final List data = response.data;
        return data.map((json) => ExpenseModel.fromJson(json)).toList();
      }
      return [];
    } on DioException catch (e) {
      throw Exception(
        e.response?.data['message'] ?? 'Gagal mengambil data pengeluaran',
      );
    }
  }

  // 1. Upload file fisik ke NestJS (Multer) lalu ambil array URL-nya
  static Future<List<String>> uploadImages(List<String> localPaths) async {
    if (localPaths.isEmpty) return [];

    try {
      final formData = FormData();
      for (final path in localPaths) {
        formData.files.add(
          MapEntry(
            'images', // Harus sama dengan nama field di FilesInterceptor('images') NestJS
            await MultipartFile.fromFile(
              path,
              filename: path.split('/').last,
            ),
          ),
        );
      }

      final response = await api.post(
        '/expenses/upload',
        data: formData,
        // Wajib di-override karena di helper/dio.dart default header-nya application/json
        options: Options(contentType: 'multipart/form-data'),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return List<String>.from(response.data['urls'] ?? []);
      }
      throw Exception('Gagal mengunggah gambar');
    } on DioException catch (e) {
      throw Exception(
        e.response?.data['message'] ?? 'Gagal mengunggah gambar struk',
      );
    }
  }

  // 2. Bikin pengeluaran baru (otomatis upload foto dulu kalau ada)
  static Future<ExpenseModel> createExpense({
    required String title,
    required String subtitle,
    required int nominal,
    List<String> image = const [],
    required int userId,
    required int categoryId,
    required int walletId,
  }) async {
    try {
      // Ubah path lokal HP menjadi list URL dari server NestJS
      final List<String> uploadedUrls = await uploadImages(image);

      final response = await api.post(
        '/expenses',
        data: {
          'title': title,
          'subtitle': subtitle,
          'nominal': nominal,
          'image': uploadedUrls, // Contoh isi: ["/uploads/1732501-struk.jpg"] atau []
          'user_id': userId,
          'category_id': categoryId,
          'wallet_id': walletId,
        },
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return ExpenseModel.fromJson(response.data);
      }
      throw Exception('Gagal mencatat pengeluaran');
    } on DioException catch (e) {
      throw Exception(
        e.response?.data['message'] ?? 'Gagal mencatat pengeluaran',
      );
    }
  }
}