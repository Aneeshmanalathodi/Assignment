import 'package:flutter/foundation.dart';
import '../models/country.dart';
import '../services/api_service.dart';

class CountryProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Country> _countries = [];
  bool _isLoading = false;
  String? _error;

  List<Country> get countries => _countries;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadCountries() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _countries = await _apiService.getCountries();
      _error = null;
    } catch (e) {
      _error = e.toString();
      _countries = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Country? getCountryByCode(String code) {
    try {
      return _countries.firstWhere((country) => country.code == code);
    } catch (e) {
      return null;
    }
  }
}