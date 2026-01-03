class UserProfile {
  final String id;
  final String firstName;
  final String lastName;
  final String? email;
  final String? avatarUrl;
  final String? companyName;
  final String? siret;
  final String? address;

  UserProfile({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.email,
    this.avatarUrl,
    this.companyName,
    this.siret,
    this.address,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      firstName: json['first_name'] as String? ?? 'User',
      lastName: json['last_name'] as String? ?? '',
      email: json['email'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      companyName: json['company_name'] as String?,
      siret: json['siret'] as String?,
      address: json['address'] as String?,
    );
  }

  String get fullName => '$firstName $lastName'.trim();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      'avatar_url': avatarUrl,
      'company_name': companyName,
      'siret': siret,
      'address': address,
    };
  }
}
