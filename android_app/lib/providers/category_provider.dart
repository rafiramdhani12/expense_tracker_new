import 'package:flutter/material.dart';
import 'package:android_app/models/category_model.dart';
import 'package:android_app/services/category_service.dart';

class CategoryProvider with ChangeNotifier {
  List<CategoryModel> _categories = [];
  bool _isLoading = false;

  List<CategoryModel> get categories => _categories;
  bool get isLoading => _isLoading;

  Future<void> fetchCategories(int userId) async {
    _isLoading = true;
    notifyListeners();
    try {
      _categories = await CategoryService.getCategories(userId);
    } catch (e) {
      debugPrint(e.toString());
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addCategory(String name, int userId) async {
    try {
      final newCategory = await CategoryService.createCategory(name, userId);
      _categories.add(newCategory);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint(e.toString());
      return false;
    }
  }

  Future<bool> editCategory(int id, String name) async {
    try {
      await CategoryService.updateCategory(id, name);
      final index = _categories.indexWhere((c) => c.id == id);
      if (index != -1) {
        _categories[index] = CategoryModel(
          id: id,
          name: name,
          userId: _categories[index].userId,
        );
        notifyListeners();
      }
      return true;
    } catch (e) {
      debugPrint(e.toString());
      return false;
    }
  }

  Future<bool> removeCategory(int id) async {
    try {
      await CategoryService.deleteCategory(id);
      _categories.removeWhere((c) => c.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint(e.toString());
      return false;
    }
  }
}