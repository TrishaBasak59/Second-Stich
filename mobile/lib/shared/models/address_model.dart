class AddressModel {
  const AddressModel({
    required this.id,
    required this.label,
    required this.recipientName,
    required this.phone,
    required this.street,
    required this.area,
    required this.city,
    this.postalCode = '',
    this.notes = '',
    this.latitude,
    this.longitude,
    this.isDefault = false,
  });

  final String id;
  final String label;
  final String recipientName;
  final String phone;
  final String street;
  final String area;
  final String city;
  final String postalCode;
  final String notes;
  final double? latitude;
  final double? longitude;
  final bool isDefault;

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      label: (json['label'] ?? 'Home').toString(),
      recipientName: (json['recipientName'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      street: (json['street'] ?? '').toString(),
      area: (json['area'] ?? '').toString(),
      city: (json['city'] ?? 'Dhaka').toString(),
      postalCode: (json['postalCode'] ?? '').toString(),
      notes: (json['notes'] ?? '').toString(),
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      isDefault: json['isDefault'] == true,
    );
  }

  String get summaryLine => '$street, $area, $city';
}
