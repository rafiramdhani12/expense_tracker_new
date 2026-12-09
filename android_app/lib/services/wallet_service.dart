import 'package:dio/dio.dart';
import 'package:android_app/helper/dio.dart';
import 'package:android_app/models/wallet_model.dart';

class WalletService {
  static Future<List<WalletModel>> getWalletsByUserId(int userId) async {
    try {
      // Catatan: Jika di WalletsController NestJS pakai query (?userId=$userId),
      // ubah path di bawah menjadi '/wallets' dengan queryParameters: {'userId': userId}
      final response = await api.get('/wallets/user/$userId');

      if (response.statusCode == 200) {
        final dynamic rawData = response.data is List
            ? response.data
            : (response.data['data'] ?? []);

        return (rawData as List)
            .map((json) => WalletModel.fromJson(json))
            .toList();
      }
      return [];
    } on DioException catch (e) {
      throw Exception(
        e.response?.data['message'] ?? 'Gagal mengambil data dompet',
      );
    }
  }

  static Future<WalletModel> createWallet(String name, int userId) async {
    try {
      final response = await api.post('/wallets', data: {
        'name': name,
        'user_id': userId,
      });

      if (response.statusCode == 200 || response.statusCode == 201) {
        dynamic rawData = response.data;

        // Antisipasi jika response dibungkus key 'data' atau berbentuk array dari Drizzle .returning()
        if (rawData is Map && rawData.containsKey('data')) {
          rawData = rawData['data'];
        }
        if (rawData is List && rawData.isNotEmpty) {
          rawData = rawData.first;
        }

        return WalletModel.fromJson(rawData as Map<String, dynamic>);
      }
      throw Exception('Gagal membuat wallet');
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Gagal membuat wallet');
    }
  }

  static Future<void> updateWalletName(int id, String name) async {
    try {
      await api.patch('/wallets/$id', data: {'name': name});
    } on DioException catch (e) {
      throw Exception(
        e.response?.data['message'] ?? 'Gagal update nama dompet',
      );
    }
  }

  static Future<void> deleteWallet(int id) async {
    try {
      await api.delete('/wallets/$id');
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Gagal hapus wallet');
    }
  }
}