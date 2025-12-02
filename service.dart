class ClinicService {
  final int id;
  final String name;
  final String? description;
  final double? basePrice;

  ClinicService({
    required this.id,
    required this.name,
    this.description,
    this.basePrice,
  });

  factory ClinicService.fromJson(Map<String, dynamic> json) {
    return ClinicService(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      basePrice: json['base_price'] == null
          ? null
          : double.tryParse(json['base_price'].toString()),
    );
  }
}
