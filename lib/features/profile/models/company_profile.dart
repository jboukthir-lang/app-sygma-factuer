class CompanyProfile {
  final String id;
  final String userId;

  // Company Information
  final String companyName;
  final String? siret;
  final String? siren;
  final String? tvaNumber;
  final String? legalForm; // SARL, SAS, EURL, Auto-entrepreneur, etc.
  final double? capital;
  final String? rcsCity;
  final String? rcsNumber;

  // Contact Information
  final String? address;
  final String? postalCode;
  final String? city;
  final String? country;
  final String? phone;
  final String? email;
  final String? website;

  // Branding
  final String? logoUrl;
  final String? primaryColor;
  final String? secondaryColor;

  // Bank Details
  final String? iban;
  final String? bic;
  final String? bankName;

  // Invoice Settings
  final int defaultPaymentTerms; // in days
  final double defaultLatePenaltyRate; // percentage
  final double defaultRecoveryFee; // fixed amount in euros
  final String? invoicePrefix; // e.g., "INV", "FACT"
  final int? lastInvoiceNumber;
  final String? invoiceFooterText;
  final String? defaultNotes;

  // TVA Settings
  final bool isTvaExempt;
  final String? tvaExemptionReason;

  final DateTime createdAt;
  final DateTime updatedAt;

  CompanyProfile({
    required this.id,
    required this.userId,
    required this.companyName,
    this.siret,
    this.siren,
    this.tvaNumber,
    this.legalForm,
    this.capital,
    this.rcsCity,
    this.rcsNumber,
    this.address,
    this.postalCode,
    this.city,
    this.country = 'France',
    this.phone,
    this.email,
    this.website,
    this.logoUrl,
    this.primaryColor,
    this.secondaryColor,
    this.iban,
    this.bic,
    this.bankName,
    this.defaultPaymentTerms = 30,
    this.defaultLatePenaltyRate = 10.0,
    this.defaultRecoveryFee = 40.0,
    this.invoicePrefix = 'FACT',
    this.lastInvoiceNumber = 0,
    this.invoiceFooterText,
    this.defaultNotes,
    this.isTvaExempt = false,
    this.tvaExemptionReason,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CompanyProfile.fromJson(Map<String, dynamic> json) {
    return CompanyProfile(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      companyName: json['company_name'] as String,
      siret: json['siret'] as String?,
      siren: json['siren'] as String?,
      tvaNumber: json['tva_number'] as String?,
      legalForm: json['legal_form'] as String?,
      capital: (json['capital'] as num?)?.toDouble(),
      rcsCity: json['rcs_city'] as String?,
      rcsNumber: json['rcs_number'] as String?,
      address: json['address'] as String?,
      postalCode: json['postal_code'] as String?,
      city: json['city'] as String?,
      country: json['country'] as String? ?? 'France',
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      website: json['website'] as String?,
      logoUrl: json['logo_url'] as String?,
      primaryColor: json['primary_color'] as String?,
      secondaryColor: json['secondary_color'] as String?,
      iban: json['iban'] as String?,
      bic: json['bic'] as String?,
      bankName: json['bank_name'] as String?,
      defaultPaymentTerms: json['default_payment_terms'] as int? ?? 30,
      defaultLatePenaltyRate:
          (json['default_late_penalty_rate'] as num?)?.toDouble() ?? 10.0,
      defaultRecoveryFee:
          (json['default_recovery_fee'] as num?)?.toDouble() ?? 40.0,
      invoicePrefix: json['invoice_prefix'] as String? ?? 'FACT',
      lastInvoiceNumber: json['last_invoice_number'] as int? ?? 0,
      invoiceFooterText: json['invoice_footer_text'] as String?,
      defaultNotes: json['default_notes'] as String?,
      isTvaExempt: json['is_tva_exempt'] as bool? ?? false,
      tvaExemptionReason: json['tva_exemption_reason'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'company_name': companyName,
      'siret': siret,
      'siren': siren,
      'tva_number': tvaNumber,
      'legal_form': legalForm,
      'capital': capital,
      'rcs_city': rcsCity,
      'rcs_number': rcsNumber,
      'address': address,
      'postal_code': postalCode,
      'city': city,
      'country': country,
      'phone': phone,
      'email': email,
      'website': website,
      'logo_url': logoUrl,
      'primary_color': primaryColor,
      'secondary_color': secondaryColor,
      'iban': iban,
      'bic': bic,
      'bank_name': bankName,
      'default_payment_terms': defaultPaymentTerms,
      'default_late_penalty_rate': defaultLatePenaltyRate,
      'default_recovery_fee': defaultRecoveryFee,
      'invoice_prefix': invoicePrefix,
      'last_invoice_number': lastInvoiceNumber,
      'invoice_footer_text': invoiceFooterText,
      'default_notes': defaultNotes,
      'is_tva_exempt': isTvaExempt,
      'tva_exemption_reason': tvaExemptionReason,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  CompanyProfile copyWith({
    String? id,
    String? userId,
    String? companyName,
    String? siret,
    String? siren,
    String? tvaNumber,
    String? legalForm,
    double? capital,
    String? rcsCity,
    String? rcsNumber,
    String? address,
    String? postalCode,
    String? city,
    String? country,
    String? phone,
    String? email,
    String? website,
    String? logoUrl,
    String? primaryColor,
    String? secondaryColor,
    String? iban,
    String? bic,
    String? bankName,
    int? defaultPaymentTerms,
    double? defaultLatePenaltyRate,
    double? defaultRecoveryFee,
    String? invoicePrefix,
    int? lastInvoiceNumber,
    String? invoiceFooterText,
    String? defaultNotes,
    bool? isTvaExempt,
    String? tvaExemptionReason,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CompanyProfile(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      companyName: companyName ?? this.companyName,
      siret: siret ?? this.siret,
      siren: siren ?? this.siren,
      tvaNumber: tvaNumber ?? this.tvaNumber,
      legalForm: legalForm ?? this.legalForm,
      capital: capital ?? this.capital,
      rcsCity: rcsCity ?? this.rcsCity,
      rcsNumber: rcsNumber ?? this.rcsNumber,
      address: address ?? this.address,
      postalCode: postalCode ?? this.postalCode,
      city: city ?? this.city,
      country: country ?? this.country,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      website: website ?? this.website,
      logoUrl: logoUrl ?? this.logoUrl,
      primaryColor: primaryColor ?? this.primaryColor,
      secondaryColor: secondaryColor ?? this.secondaryColor,
      iban: iban ?? this.iban,
      bic: bic ?? this.bic,
      bankName: bankName ?? this.bankName,
      defaultPaymentTerms: defaultPaymentTerms ?? this.defaultPaymentTerms,
      defaultLatePenaltyRate:
          defaultLatePenaltyRate ?? this.defaultLatePenaltyRate,
      defaultRecoveryFee: defaultRecoveryFee ?? this.defaultRecoveryFee,
      invoicePrefix: invoicePrefix ?? this.invoicePrefix,
      lastInvoiceNumber: lastInvoiceNumber ?? this.lastInvoiceNumber,
      invoiceFooterText: invoiceFooterText ?? this.invoiceFooterText,
      defaultNotes: defaultNotes ?? this.defaultNotes,
      isTvaExempt: isTvaExempt ?? this.isTvaExempt,
      tvaExemptionReason: tvaExemptionReason ?? this.tvaExemptionReason,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  String get fullAddress {
    final parts = [
      address,
      postalCode,
      city,
      country,
    ].where((part) => part != null && part.isNotEmpty).toList();
    return parts.join(', ');
  }

  String get legalIdentification {
    final parts = <String>[];
    if (siret != null) parts.add('SIRET: $siret');
    if (tvaNumber != null) parts.add('TVA: $tvaNumber');
    if (rcsCity != null && rcsNumber != null) {
      parts.add('RCS $rcsCity $rcsNumber');
    }
    return parts.join(' • ');
  }
}
