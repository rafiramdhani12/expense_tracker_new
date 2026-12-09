import 'package:flutter/material.dart';
import 'package:android_app/models/wallet_model.dart';
import 'package:android_app/services/wallet_service.dart';

class WalletProvider with ChangeNotifier {
  List<WalletModel> _wallets = [];
  bool _isLoading = false;

  List<WalletModel> get wallets => _wallets;
  bool get isLoading => _isLoading;

  Future<void> fetchWallets(int userId) async {
    _isLoading = true;
    notifyListeners();
    try {
      _wallets = await WalletService.getWalletsByUserId(userId);
    } catch (e) {
      debugPrint(e.toString());
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addWallet(String name, int userId) async {
    try {
      final newWallet = await WalletService.createWallet(name, userId);
      _wallets.add(newWallet);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint(e.toString());
      return false;
    }
  }

  Future<bool> editWallet(int id, String name) async {
    try {
      await WalletService.updateWalletName(id, name);
      final index = _wallets.indexWhere((w) => w.id == id);
      if (index != -1) {
        _wallets[index] = WalletModel(
          id: id,
          name: name,
          userId: _wallets[index].userId,
        );
        notifyListeners();
      }
      return true;
    } catch (e) {
      debugPrint(e.toString());
      return false;
    }
  }

  Future<bool> removeWallet(int id) async {
    try {
      await WalletService.deleteWallet(id);
      _wallets.removeWhere((w) => w.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint(e.toString());
      return false;
    }
  }
}