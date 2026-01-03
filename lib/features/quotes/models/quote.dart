class Quote {
  final String id;
  final String userId;
  final String clientId;
  final String quoteNumber;
  final DateTime issueDate;
  final DateTime validUntil;
  final double totalAmount;
  final String status; // draft, sent, accepted, rejected, expired
  final List<QuoteItem> items;
  final String? notes;
  final String? terms;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? convertedToInvoiceId;

  Quote({
    required this.id,
    required this.userId,
    required this.clientId,
    required this.quoteNumber,
    required this.issueDate,
    required this.validUntil,
    required this.totalAmount,
    required this.status,
    required this.items,
    this.notes,
    this.terms,
    required this.createdAt,
    required this.updatedAt,
    this.convertedToInvoiceId,
  });

  factory Quote.fromJson(Map<String, dynamic> json) {
    return Quote(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      clientId: json['client_id'] as String,
      quoteNumber: json['quote_number'] as String,
      issueDate: DateTime.parse(json['issue_date'] as String),
      validUntil: DateTime.parse(json['valid_until'] as String),
      totalAmount: (json['total_amount'] as num).toDouble(),
      status: json['status'] as String,
      items: (json['items'] as List<dynamic>)
          .map((e) => QuoteItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      notes: json['notes'] as String?,
      terms: json['terms'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      convertedToInvoiceId: json['converted_to_invoice_id'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'client_id': clientId,
      'quote_number': quoteNumber,
      'issue_date': issueDate.toIso8601String(),
      'valid_until': validUntil.toIso8601String(),
      'total_amount': totalAmount,
      'status': status,
      'items': items.map((e) => e.toJson()).toList(),
      'notes': notes,
      'terms': terms,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'converted_to_invoice_id': convertedToInvoiceId,
    };
  }

  Quote copyWith({
    String? id,
    String? userId,
    String? clientId,
    String? quoteNumber,
    DateTime? issueDate,
    DateTime? validUntil,
    double? totalAmount,
    String? status,
    List<QuoteItem>? items,
    String? notes,
    String? terms,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? convertedToInvoiceId,
  }) {
    return Quote(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      clientId: clientId ?? this.clientId,
      quoteNumber: quoteNumber ?? this.quoteNumber,
      issueDate: issueDate ?? this.issueDate,
      validUntil: validUntil ?? this.validUntil,
      totalAmount: totalAmount ?? this.totalAmount,
      status: status ?? this.status,
      items: items ?? this.items,
      notes: notes ?? this.notes,
      terms: terms ?? this.terms,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      convertedToInvoiceId: convertedToInvoiceId ?? this.convertedToInvoiceId,
    );
  }

  bool get isExpired => DateTime.now().isAfter(validUntil) && status == 'sent';
  bool get canConvert => status == 'accepted' && convertedToInvoiceId == null;
}

class QuoteItem {
  final String description;
  final double quantity;
  final double unitPrice;
  final double tvaRate;

  QuoteItem({
    required this.description,
    required this.quantity,
    required this.unitPrice,
    required this.tvaRate,
  });

  double get subtotal => quantity * unitPrice;
  double get tvaAmount => subtotal * (tvaRate / 100);
  double get total => subtotal + tvaAmount;

  factory QuoteItem.fromJson(Map<String, dynamic> json) {
    return QuoteItem(
      description: json['description'] as String,
      quantity: (json['quantity'] as num).toDouble(),
      unitPrice: (json['unit_price'] as num).toDouble(),
      tvaRate: (json['tva_rate'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'description': description,
      'quantity': quantity,
      'unit_price': unitPrice,
      'tva_rate': tvaRate,
    };
  }
}
