enum ListingType {
  product,
  service;

  static ListingType? fromValue(Object? value) {
    return switch (value) {
      'product' => ListingType.product,
      'service' => ListingType.service,
      _ => null,
    };
  }

  String get label => this == ListingType.product ? 'Product' : 'Service';
}

class Listing {
  const Listing({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.category,
    required this.sellerName,
    required this.locality,
    required this.createdAt,
    this.priceLabel,
    this.contactPhone,
    this.contactUrl,
    this.distanceMeters,
  });

  final String id;
  final ListingType type;
  final String title;
  final String description;
  final String category;
  final String sellerName;
  final String locality;
  final DateTime createdAt;
  final String? priceLabel;
  final String? contactPhone;
  final String? contactUrl;
  final int? distanceMeters;

  factory Listing.fromMap(Map<String, dynamic> map) {
    final type = ListingType.fromValue(map['listing_type']);
    if (type == null) throw const FormatException('Unknown listing type.');

    final createdAtValue = map['created_at'];
    final createdAt = createdAtValue is String
        ? DateTime.tryParse(createdAtValue)
        : null;
    final rawDistance = map['distance_meters'];

    return Listing(
      id: _requiredString(map, 'id'),
      type: type,
      title: _requiredString(map, 'title'),
      description: _optionalString(map['description']) ?? '',
      category: _requiredString(map, 'category'),
      sellerName: _requiredString(map, 'seller_name'),
      locality: _requiredString(map, 'locality'),
      createdAt: createdAt ?? DateTime.fromMillisecondsSinceEpoch(0),
      priceLabel: _optionalString(map['price_label']),
      contactPhone: _optionalString(map['contact_phone']),
      contactUrl: _optionalString(map['contact_url']),
      distanceMeters: rawDistance is num ? rawDistance.round() : null,
    );
  }

  static String _requiredString(Map<String, dynamic> map, String key) {
    final value = map[key];
    if (value is! String || value.trim().isEmpty) {
      throw FormatException('Listing is missing $key.');
    }
    return value.trim();
  }

  static String? _optionalString(Object? value) {
    if (value is! String || value.trim().isEmpty) return null;
    return value.trim();
  }

  String get distanceLabel {
    final distance = distanceMeters;
    if (distance == null) return locality;
    if (distance < 1000) return '$distance m away';
    final kilometres = distance / 1000;
    return kilometres.toStringAsFixed(kilometres < 10 ? 1 : 0) + ' km away';
  }
}
