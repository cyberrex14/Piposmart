class TransactionModel {
  final int id;
  final String orderCode;
  final int customerId;
  final int userId;
  final DateTime orderDate;
  final DateTime? pickupDate;
  final double subtotal;
  final double discount;
  final double totalAmount;
  final String? notes;
  final String status;
  final List<TransactionDetailModel> details;
  final List<PaymentModel> payments;
  final List<Map<String, dynamic>> statusHistories;
  final DateTime? createdAt;

  const TransactionModel({
    required this.id,
    required this.orderCode,
    required this.customerId,
    required this.userId,
    required this.orderDate,
    this.pickupDate,
    required this.subtotal,
    required this.discount,
    required this.totalAmount,
    this.notes,
    required this.status,
    this.details = const [],
    this.payments = const [],
    this.statusHistories = const [],
    this.createdAt,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    double parseAmount(dynamic value) {
      return double.tryParse(value?.toString() ?? '') ?? 0;
    }

    DateTime parseDate(dynamic value) {
      return DateTime.tryParse(value?.toString() ?? '') ?? DateTime.now();
    }

    return TransactionModel(
      id: int.parse(json['id'].toString()),
      orderCode: json['order_code']?.toString() ?? '',
      customerId: int.parse(json['customer_id'].toString()),
      userId: int.parse(json['user_id'].toString()),
      orderDate: parseDate(json['order_date']),
      pickupDate: json['pickup_date'] == null
          ? null
          : parseDate(json['pickup_date']),
      subtotal: parseAmount(json['subtotal']),
      discount: parseAmount(json['discount']),
      totalAmount: parseAmount(json['total_amount']),
      notes: json['notes']?.toString(),
      status: json['status']?.toString() ?? 'pending',
      details: (json['details'] as List? ?? [])
          .map(
            (item) => TransactionDetailModel.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList(),
      payments: (json['payments'] as List? ?? [])
          .map((item) => PaymentModel.fromJson(Map<String, dynamic>.from(item)))
          .toList(),
      statusHistories: (json['status_histories'] as List? ?? [])
          .map((item) => Map<String, dynamic>.from(item))
          .toList(),
      createdAt: json['created_at'] == null
          ? null
          : parseDate(json['created_at']),
    );
  }
}

class TransactionDetailModel {
  final int id;
  final int orderId;
  final int serviceId;
  final String serviceName;
  final double quantity;
  final String unit;
  final double unitPrice;
  final double subtotal;

  const TransactionDetailModel({
    required this.id,
    required this.orderId,
    required this.serviceId,
    required this.serviceName,
    required this.quantity,
    required this.unit,
    required this.unitPrice,
    required this.subtotal,
  });

  factory TransactionDetailModel.fromJson(Map<String, dynamic> json) {
    double number(dynamic value) =>
        double.tryParse(value?.toString() ?? '') ?? 0;

    return TransactionDetailModel(
      id: int.parse(json['id'].toString()),
      orderId: int.parse(json['order_id'].toString()),
      serviceId: int.parse(json['service_id'].toString()),
      serviceName: json['service_name']?.toString() ?? '',
      quantity: number(json['quantity']),
      unit: json['unit']?.toString() ?? '',
      unitPrice: number(json['unit_price']),
      subtotal: number(json['subtotal']),
    );
  }
}

class PaymentModel {
  final int id;
  final int orderId;
  final String paymentCode;
  final double amount;
  final String paymentMethod;
  final String paymentStatus;
  final DateTime? paidAt;

  const PaymentModel({
    required this.id,
    required this.orderId,
    required this.paymentCode,
    required this.amount,
    required this.paymentMethod,
    required this.paymentStatus,
    this.paidAt,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      id: int.parse(json['id'].toString()),
      orderId: int.parse(json['order_id'].toString()),
      paymentCode: json['payment_code']?.toString() ?? '',
      amount: double.tryParse(json['amount'].toString()) ?? 0,
      paymentMethod: json['payment_method']?.toString() ?? '',
      paymentStatus: json['payment_status']?.toString() ?? '',
      paidAt: json['paid_at'] == null
          ? null
          : DateTime.tryParse(json['paid_at'].toString()),
    );
  }
}
