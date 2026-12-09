import 'package:flutter/material.dart';
import 'package:android_app/models/user_model.dart';
import 'package:android_app/services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  bool _isLoading = false;
  UserModel? _user; // State untuk menyimpan user yang sedang login

  // Getter supaya variabel nggak bisa diubah langsung dari luar
  bool get isLoading => _isLoading;
  UserModel? get user => _user;

  Future<bool> login(String username, String pin) async {
    _isLoading = true;
    notifyListeners(); // Kasih tau UI (halaman) buat re-render (nampilin loading)

    try {
      _user = await AuthService.login(username: username, pin: pin);
      _isLoading = false;
      notifyListeners(); // Kasih tau UI loading selesai
      return true; // Berhasil login
    } catch (e) {
      _isLoading = false;
      notifyListeners(); 
      rethrow; // Lempar errornya ke UI biar bisa ditampilin di SnackBar
    }
  }

  Future<bool> register(String username , String pin) async {
    _isLoading = true;
    notifyListeners();
    try {
      _user = await AuthService.register(username: username, pin: pin);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }


  void logout(){
    _user = null;
    notifyListeners();
  }


}