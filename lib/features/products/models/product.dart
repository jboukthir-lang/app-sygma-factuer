class Product {
  final String id;
  final String userId;
  final String name;
  final String? description;
  final String? sku;
  final String? category;
  final double unitPrice;
  final double tvaRate;
  final String unit;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  Product({
    required this.id,
    required this.userId,
    required this.name,
    this.description,
    this.sku,
    this.category,
    required this.unitPrice,
    this.tvaRate = 20.0,
    this.unit = 'unité',
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      sku: json['sku'] as String?,
      category: json['category'] as String?,
      unitPrice: (json['unit_price'] as num).toDouble(),
      tvaRate: (json['tva_rate'] as num?)?.toDouble() ?? 20.0,
      unit: json['unit'] as String? ?? 'unité',
      isActive: json['is_active'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'description': description,
      'sku': sku,
      'category': category,
      'unit_price': unitPrice,
      'tva_rate': tvaRate,
      'unit': unit,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Product copyWith({
    String? id,
    String? userId,
    String? name,
    String? description,
    String? sku,
    String? category,
    double? unitPrice,
    double? tvaRate,
    String? unit,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Product(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      description: description ?? this.description,
      sku: sku ?? this.sku,
      category: category ?? this.category,
      unitPrice: unitPrice ?? this.unitPrice,
      tvaRate: tvaRate ?? this.tvaRate,
      unit: unit ?? this.unit,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
