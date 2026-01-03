class Client {
  final String id;
  final String userId;
  final String name; // maps to company_name or contact_name depending on type
  final String email;
  final String? phone;
  final String? address;
  final String? siret;
  final String? siren;
  final String? vatNumber;
  final bool isProfessional;
  final DateTime createdAt;
  final DateTime updatedAt;

  Client({
    required this.id,
    required this.userId,
    required this.name,
    required this.email,
    this.phone,
    this.address,
    this.siret,
    this.siren,
    this.vatNumber,
    this.isProfessional = false,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Client.fromJson(Map<String, dynamic> json) {
    return Client(
      id: json['id'] as String? ?? '',
      userId: json['user_id'] as String? ?? '',
      name: json['name'] as String? ?? 'Client Inconnu',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String?,
      address: json['address'] as String?,
      siret: json['siret'] as String?,
      siren: json['siren'] as String?,
      vatNumber: json['vat_number'] as String?,
      isProfessional: json['is_professional'] as bool? ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
      'siret': siret,
      'siren': siren,
      'vat_number': vatNumber,
      'is_professional': isProfessional,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Client copyWith({
    String? id,
    String? userId,
    String? name,
    String? email,
    String? phone,
    String? address,
    String? siret,
    String? siren,
    String? vatNumber,
    bool? isProfessional,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Client(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      siret: siret ?? this.siret,
      siren: siren ?? this.siren,
      vatNumber: vatNumber ?? this.vatNumber,
      isProfessional: isProfessional ?? this.isProfessional,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
