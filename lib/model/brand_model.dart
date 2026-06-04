class BrandModel {
  final String id;
  final String name;
  final String? logoUrl;
  final String? description;
  final DateTime? createdAt;

  const BrandModel({
    required this.id,
    required this.name,
    this.logoUrl,
    this.description,
    this.createdAt,
  });

  factory BrandModel.fromJson(Map<String, dynamic> json) {
    return BrandModel(
      id: (json['id'] ?? json['brand_id'] ?? '') as String,
      name: (json['name'] ?? json['brand_name'] ?? '') as String,
      logoUrl: json['logo_url'] as String?,
      description: json['description'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'logo_url': logoUrl,
        'description': description,
        'created_at': createdAt?.toIso8601String(),
      };
}
