class EarningsResponse {
  final String period;
  final DateTime startDate;
  final DateTime endDate;
  final EarningsSummary summary;
  final Map<String, int> paymentMethods;
  final Map<String, SalesByDay> salesByDay;
  final List<RecentSale> recentSales;

  EarningsResponse({
    required this.period,
    required this.startDate,
    required this.endDate,
    required this.summary,
    required this.paymentMethods,
    required this.salesByDay,
    required this.recentSales,
  });

  factory EarningsResponse.fromJson(Map<String, dynamic> json) {
    return EarningsResponse(
      period: json['period'] as String,
      startDate: DateTime.parse(json['startDate'] as String),
      endDate: DateTime.parse(json['endDate'] as String),
      summary: EarningsSummary.fromJson(json['summary'] as Map<String, dynamic>),
      paymentMethods: Map<String, int>.from(json['paymentMethods'] as Map),
      salesByDay: (json['salesByDay'] as Map<String, dynamic>).map((key, value) => MapEntry(key, SalesByDay.fromJson(value as Map<String, dynamic>))),
      recentSales: (json['recentSales'] as List<dynamic>).map((item) => RecentSale.fromJson(item as Map<String, dynamic>)).toList(),
    );
  }
}

class EarningsSummary {
  final int totalSales;
  final double totalRevenue;
  final double totalCommission;
  final double grossProfit;
  final double averageSaleAmount;
  final double pendingCommission;

  EarningsSummary({
    required this.totalSales,
    required this.totalRevenue,
    required this.totalCommission,
    required this.grossProfit,
    required this.averageSaleAmount,
    required this.pendingCommission,
  });

  factory EarningsSummary.fromJson(Map<String, dynamic> json) {
    double parseDouble(dynamic value) {
      if (value is num) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    return EarningsSummary(
      totalSales: json['totalSales'] is int ? json['totalSales'] as int : int.tryParse(json['totalSales'].toString()) ?? 0,
      totalRevenue: parseDouble(json['totalRevenue']),
      totalCommission: parseDouble(json['totalCommission']),
      grossProfit: parseDouble(json['grossProfit']),
      averageSaleAmount: parseDouble(json['averageSaleAmount']),
      pendingCommission: parseDouble(json['pendingCommission']),
    );
  }
}

class SalesByDay {
  final int count;
  final double amount;

  SalesByDay({required this.count, required this.amount});

  factory SalesByDay.fromJson(Map<String, dynamic> json) {
    double parseDouble(dynamic value) {
      if (value is num) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    return SalesByDay(count: json['count'] is int ? json['count'] as int : int.tryParse(json['count'].toString()) ?? 0, amount: parseDouble(json['amount']));
  }
}

class RecentSale {
  final int id;
  final String? productName;
  final double amount;
  final double? commission;
  final DateTime soldAt;
  final String? paymentMethod;

  RecentSale({required this.id, this.productName, required this.amount, this.commission, required this.soldAt, this.paymentMethod});

  factory RecentSale.fromJson(Map<String, dynamic> json) {
    double? parseDouble(dynamic value) {
      if (value == null) return null;
      if (value is num) return value.toDouble();
      if (value is String) return double.tryParse(value);
      return null;
    }

    return RecentSale(
      id: json['id'] is int ? json['id'] as int : int.tryParse(json['id'].toString()) ?? 0,
      productName: json['productName'] as String?,
      amount: parseDouble(json['amount']) ?? 0.0,
      commission: parseDouble(json['commission']),
      soldAt: DateTime.parse(json['soldAt'] as String),
      paymentMethod: json['paymentMethod'] as String?,
    );
  }
}
