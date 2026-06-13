import 'package:flutter/material.dart';

class AppState extends ChangeNotifier {
  bool _isLoading = false;
  String _errorMessage = '';
  int _selectedTabIndex = 0;

  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  int get selectedTabIndex => _selectedTabIndex;

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = '';
    notifyListeners();
  }

  void setSelectedTab(int index) {
    _selectedTabIndex = index;
    notifyListeners();
  }
}
