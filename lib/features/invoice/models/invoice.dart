class Invoice {
  final String id;
  final String userId;
  final String clientId;
  final String invoiceNumber;
  final DateTime issueDate;
  final DateTime? dueDate; // Made nullable
  final double totalAmount;
  final String status;
  final List<InvoiceItem> items;
  final String? notes;

  // French Compliance
  final String?
  operationType; // 'livraison_de_bien' or 'prestation_de_services'
  final String? deliveryAddress;
  final String? tvaExemptionText;
  final int paymentTermsDays;
  final double latePaymentPenaltyRate;
  final double recoveryFee;

  final DateTime createdAt;
  final DateTime updatedAt;

  Invoice({
    required this.id,
    required this.userId,
    required this.clientId,
    required this.invoiceNumber,
    required this.issueDate,
    this.dueDate, // Made optional
    required this.totalAmount,
    required this.status,
    required this.items,
    this.notes,
    this.operationType,
    this.deliveryAddress,
    this.tvaExemptionText,
    this.paymentTermsDays = 30,
    this.latePaymentPenaltyRate = 10.0,
    this.recoveryFee = 40.0,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Invoice.fromJson(Map<String, dynamic> json) {
    return Invoice(
      id: json['id'] as String? ?? '',
      userId: json['user_id'] as String? ?? '',
      clientId: json['client_id'] as String? ?? '',
      invoiceNumber:
          json['invoice_number'] as String? ??
          'BS-${json['id'].toString().substring(0, 4)}',
      issueDate: json['issue_date'] != null
          ? DateTime.parse(json['issue_date'] as String)
          : DateTime.now(),
      dueDate: json['due_date'] != null
          ? DateTime.parse(json['due_date'] as String)
          : null,
      totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] as String? ?? 'draft',
      items:
          (json['items'] as List<dynamic>?)
              ?.map((e) => InvoiceItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      notes: json['notes'] as String?,
      operationType: json['operation_type'] as String?,
      deliveryAddress: json['delivery_address'] as String?,
      tvaExemptionText: json['tva_exemption_text'] as String?,
      paymentTermsDays: json['payment_terms_days'] as int? ?? 30,
      latePaymentPenaltyRate:
          (json['late_payment_penalty_rate'] as num?)?.toDouble() ?? 10.0,
      recoveryFee: (json['recovery_fee'] as num?)?.toDouble() ?? 40.0,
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
      'client_id': clientId,
      'invoice_number': invoiceNumber,
      'issue_date': issueDate.toIso8601String(),
      'due_date': dueDate?.toIso8601String(),
      'total_amount': totalAmount,
      'status': status,
      'items': items.map((e) => e.toJson()).toList(),
      'notes': notes,
      'operation_type': operationType,
      'delivery_address': deliveryAddress,
      'tva_exemption_text': tvaExemptionText,
      'payment_terms_days': paymentTermsDays,
      'late_payment_penalty_rate': latePaymentPenaltyRate,
      'recovery_fee': recoveryFee,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Invoice copyWith({
    String? id,
    String? userId,
    String? clientId,
    String? invoiceNumber,
    DateTime? issueDate,
    DateTime? dueDate,
    double? totalAmount,
    String? status,
    List<InvoiceItem>? items,
    String? notes,
    String? operationType,
    String? deliveryAddress,
    String? tvaExemptionText,
    int? paymentTermsDays,
    double? latePaymentPenaltyRate,
    double? recoveryFee,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Invoice(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      clientId: clientId ?? this.clientId,
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      issueDate: issueDate ?? this.issueDate,
      dueDate: dueDate ?? this.dueDate,
      totalAmount: totalAmount ?? this.totalAmount,
      status: status ?? this.status,
      items: items ?? this.items,
      notes: notes ?? this.notes,
      operationType: operationType ?? this.operationType,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      tvaExemptionText: tvaExemptionText ?? this.tvaExemptionText,
      paymentTermsDays: paymentTermsDays ?? this.paymentTermsDays,
      latePaymentPenaltyRate:
          latePaymentPenaltyRate ?? this.latePaymentPenaltyRate,
      recoveryFee: recoveryFee ?? this.recoveryFee,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class InvoiceItem {
  final String description;
  final double quantity;
  final double unitPrice;
  final double tvaRate;
  final double total;

  InvoiceItem({
    required this.description,
    required this.quantity,
    required this.unitPrice,
    required this.tvaRate,
    required this.total,
  });

  factory InvoiceItem.fromJson(Map<String, dynamic> json) {
    return InvoiceItem(
      description: json['description'] as String? ?? '',
      quantity: (json['quantity'] as num?)?.toDouble() ?? 1.0,
      unitPrice: (json['unit_price'] as num?)?.toDouble() ?? 0.0,
      tvaRate: (json['tva_rate'] as num?)?.toDouble() ?? 20.0,
      total: (json['total'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'description': description,
      'quantity': quantity,
      'unit_price': unitPrice,
      'tva_rate': tvaRate,
      'total': total,
    };
  }
}
