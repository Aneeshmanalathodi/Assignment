import 'package:assignmentlifecycle/models/country.dart';
import 'package:flutter/foundation.dart';
import '../models/assignment_request.dart';
import '../services/api_service.dart';

class AssignmentProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  AssignmentRequest _assignmentRequest = AssignmentRequest(
    employeeName: '',
    destinationCountry: '',
    startDate: DateTime.now().add(const Duration(days: 1)),
  );

  bool _isSubmitting = false;
  String? _submitError;
  String? _submitSuccess;

  AssignmentRequest get assignmentRequest => _assignmentRequest;
  bool get isSubmitting => _isSubmitting;
  String? get submitError => _submitError;
  String? get submitSuccess => _submitSuccess;

  void updateEmployeeName(String name) {
    _assignmentRequest = _assignmentRequest.copyWith(employeeName: name);
    notifyListeners();
  }

  void updateDestinationCountry(String countryCode) {
    _assignmentRequest = _assignmentRequest.copyWith(destinationCountry: countryCode);
    notifyListeners();
  }

  void updateStartDate(DateTime date) {
    _assignmentRequest = _assignmentRequest.copyWith(startDate: date);
    notifyListeners();
  }

  void updateVisaType(String visaType) {
    _assignmentRequest = _assignmentRequest.copyWith(visaType: visaType);
    notifyListeners();
  }

  Future<void> submitAssignment() async {
    _isSubmitting = true;
    _submitError = null;
    _submitSuccess = null;
    notifyListeners();

    try {
      final response = await _apiService.createAssignment(_assignmentRequest);

      if (response['success'] == true) {
        _submitSuccess = response['message'];
        _submitError = null;
        resetForm();
      } else {
        _submitError = response['message'];
        _submitSuccess = null;
      }
    } catch (e) {
      _submitError = 'Network error: Please check your connection and try again.';
      _submitSuccess = null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  void resetForm() {
    _assignmentRequest = AssignmentRequest(
      employeeName: '',
      destinationCountry: '',
      startDate: DateTime.now().add(const Duration(days: 1)),
      visaType: null,
    );
    _submitError = null;
    _submitSuccess = null;
    notifyListeners();
  }

  void clearErrors() {
    _submitError = null;
    notifyListeners();
  }

  bool get isInternational {
    return _assignmentRequest.destinationCountry.isNotEmpty && 
           _assignmentRequest.destinationCountry != 'DOM';
  }

  // Add this method to AssignmentProvider class
void validateAndUpdateDestinationCountry(String countryCode, List<Country> availableCountries) {
  // Check if the country code exists in available countries
  final countryExists = availableCountries.any((country) => country.code == countryCode);
  
  if (countryExists) {
    _assignmentRequest = _assignmentRequest.copyWith(destinationCountry: countryCode);
  } else {
    _assignmentRequest = _assignmentRequest.copyWith(destinationCountry: '');
  }
  notifyListeners();
}
}