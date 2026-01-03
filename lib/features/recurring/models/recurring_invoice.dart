class RecurringInvoice {
  final String id;
  final String userId;
  final String clientId;
  final String templateName;
  final String frequency; // weekly, monthly, quarterly, yearly
  final DateTime startDate;
  final DateTime? endDate;
  final DateTime nextGenerationDate;
  final DateTime? lastGeneratedDate;
  final bool isActive;
  final List<RecurringInvoiceItem> items;
  final String? notes;
  final int paymentTermsDays;
  final double latePaymentPenaltyRate;
  final double recoveryFee;
  final DateTime createdAt;
  final DateTime updatedAt;

  RecurringInvoice({
    required this.id,
    required this.userId,
    required this.clientId,
    required this.templateName,
    required this.frequency,
    required this.startDate,
    this.endDate,
    required this.nextGenerationDate,
    this.lastGeneratedDate,
    this.isActive = true,
    required this.items,
    this.notes,
    this.paymentTermsDays = 30,
    this.latePaymentPenaltyRate = 10.0,
    this.recoveryFee = 40.0,
    required this.createdAt,
    required this.updatedAt,
  });

  factory RecurringInvoice.fromJson(Map<String, dynamic> json) {
    return RecurringInvoice(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      clientId: json['client_id'] as String,
      templateName: json['template_name'] as String,
      frequency: json['frequency'] as String,
      startDate: DateTime.parse(json['start_date'] as String),
      endDate: json['end_date'] != null
          ? DateTime.parse(json['end_date'] as String)
          : null,
      nextGenerationDate: DateTime.parse(
        json['next_generation_date'] as String,
      ),
      lastGeneratedDate: json['last_generated_date'] != null
          ? DateTime.parse(json['last_generated_date'] as String)
          : null,
      isActive: json['is_active'] as bool? ?? true,
      items: (json['items'] as List<dynamic>)
          .map((e) => RecurringInvoiceItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      notes: json['notes'] as String?,
      paymentTermsDays: json['payment_terms_days'] as int? ?? 30,
      latePaymentPenaltyRate:
          (json['late_payment_penalty_rate'] as num?)?.toDouble() ?? 10.0,
      recoveryFee: (json['recovery_fee'] as num?)?.toDouble() ?? 40.0,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'client_id': clientId,
      'template_name': templateName,
      'frequency': frequency,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate?.toIso8601String(),
      'next_generation_date': nextGenerationDate.toIso8601String(),
      'last_generated_date': lastGeneratedDate?.toIso8601String(),
      'is_active': isActive,
      'items': items.map((e) => e.toJson()).toList(),
      'notes': notes,
      'payment_terms_days': paymentTermsDays,
      'late_payment_penalty_rate': latePaymentPenaltyRate,
      'recovery_fee': recoveryFee,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  double get totalAmount {
    double subtotal = 0;
    for (var item in items) {
      subtotal += item.total;
    }
    return subtotal;
  }

  DateTime calculateNextDate() {
    switch (frequency) {
      case 'weekly':
        return nextGenerationDate.add(const Duration(days: 7));
      case 'monthly':
        return DateTime(
          nextGenerationDate.year,
          nextGenerationDate.month + 1,
          nextGenerationDate.day,
        );
      case 'quarterly':
        return DateTime(
          nextGenerationDate.year,
          nextGenerationDate.month + 3,
          nextGenerationDate.day,
        );
      case 'yearly':
        return DateTime(
          nextGenerationDate.year + 1,
          nextGenerationDate.month,
          nextGenerationDate.day,
        );
      default:
        return nextGenerationDate;
    }
  }
}

class RecurringInvoiceItem {
  final String description;
  final double quantity;
  final double unitPrice;
  final double tvaRate;

  RecurringInvoiceItem({
    required this.description,
    required this.quantity,
    required this.unitPrice,
    required this.tvaRate,
  });

  double get subtotal => quantity * unitPrice;
  double get tvaAmount => subtotal * (tvaRate / 100);
  double get total => subtotal + tvaAmount;

  factory RecurringInvoiceItem.fromJson(Map<String, dynamic> json) {
    return RecurringInvoiceItem(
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
