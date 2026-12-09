import 'package:dio/dio.dart';
import 'package:android_app/helper/dio.dart';
import 'package:android_app/models/user_model.dart';

class AuthService {
  static Future<UserModel> login({
    required String username,
    required String pin,
  }) async {
    try {
      final response = await api.post('/users/login', data: {
        'username': username,
        'pin': pin,
      });

      if (response.statusCode == 200 || response.statusCode == 201) {
        return UserModel.fromJson(response.data['user']);
      }
      throw Exception('Gagal mendapatkan respons valid');
    } on DioException catch (e) {
      String errorMsg = 'Terjadi kesalahan pada server';
      if (e.response != null && e.response?.data['message'] != null) {
        errorMsg = e.response!.data['message'];
      }
      throw Exception(errorMsg);
    }
  }

  static Future<UserModel> register({
    required String username,
    required String pin,
  }) async {
    try {
      final response = await api.post('/users/create', data:{
        'username': username,
        'pin': pin,
      });
      if (response.statusCode == 200 || response.statusCode == 201) {
        return UserModel.fromJson(response.data['user']);
      }
      throw Exception('Gagal mendapatkan respons valid');
    } on DioException catch (e) {
      String errorMsg = 'Terjadi kesalahan pada server';
      if (e.response != null && e.response?.data['message'] != null) {
        errorMsg = e.response!.data['message'];
      }
      throw Exception(errorMsg); 
    }
  }
}