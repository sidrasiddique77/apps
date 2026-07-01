import 'package:flutter/material.dart';
import 'package:focusflow/core/services/storage_service.dart';

class ThemeProvider with ChangeNotifier {
  final StorageService _storageService;

  ThemeProvider(this._storageService);

  bool get isDarkMode => _storageService.darkMode;

  void toggleTheme() {
    _storageService.darkMode = !_storageService.darkMode;
    notifyListeners();
  }
}
