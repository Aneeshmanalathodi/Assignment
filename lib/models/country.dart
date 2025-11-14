class Country {
  final String code;
  final String name;
  final String region;

  Country({
    required this.code,
    required this.name,
    required this.region,
  });

  factory Country.fromJson(Map<String, dynamic> json) {
    return Country(
      code: json['code'] ?? '',
      name: json['name'] ?? '',
      region: json['region'] ?? '',
    );
  }

  bool get isInternational => region.toLowerCase() != 'domestic';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Country && 
           other.code == code && 
           other.name == name;
  }

  @override
  int get hashCode => code.hashCode ^ name.hashCode;

  @override
  String toString() {
    return 'Country{code: $code, name: $name, region: $region}';
  }
}