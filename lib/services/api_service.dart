import '../models/assignment_request.dart';
import '../models/country.dart';

class ApiService {
  static const String baseUrl = 'https://mock-api.example.com/api';
  
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  // Mock countries data - in real app, this would come from API
final List<Country> _mockCountries = [
  Country(code: 'US', name: 'United States', region: 'North America'),
  Country(code: 'GB', name: 'United Kingdom', region: 'Europe'),
  Country(code: 'IN', name: 'India', region: 'Asia'),
  Country(code: 'CA', name: 'Canada', region: 'North America'),
  Country(code: 'AU', name: 'Australia', region: 'Oceania'),
  Country(code: 'DE', name: 'Germany', region: 'Europe'),
  Country(code: 'JP', name: 'Japan', region: 'Asia'),
  Country(code: 'DOM', name: 'Domestic', region: 'Domestic'),
  Country(code: 'FR', name: 'France', region: 'Europe'),
  Country(code: 'BR', name: 'Brazil', region: 'South America'),
];

  Future<List<Country>> getCountries() async {
    // Simulate API call delay
    await Future.delayed(const Duration(milliseconds: 800));
    
    // In real app, you would use:
    // final response = await http.get(Uri.parse('$baseUrl/countries'));
    // if (response.statusCode == 200) {
    //   final List<dynamic> data = json.decode(response.body);
    //   return data.map((json) => Country.fromJson(json)).toList();
    // } else {
    //   throw Exception('Failed to load countries: ${response.statusCode}');
    // }
    
    return _mockCountries;
  }

  Future<Map<String, dynamic>> createAssignment(AssignmentRequest request) async {
    // Simulate API call delay
    await Future.delayed(const Duration(seconds: 2));
    
    // Simulate random success/failure for demo (80% success rate)
    final random = DateTime.now().millisecond % 10 < 8;
    
    if (random) {
      // Success response
      return {
        'success': true,
        'message': 'Assignment created successfully!',
        'assignmentId': 'ASG-${DateTime.now().millisecondsSinceEpoch}',
        'timestamp': DateTime.now().toIso8601String(),
      };
    } else {
      // Error response
      return {
        'success': false,
        'message': 'Failed to create assignment. Server is temporarily unavailable. Please try again.',
        'error': 'SERVER_ERROR',
        'timestamp': DateTime.now().toIso8601String(),
      };
    }
  }
}