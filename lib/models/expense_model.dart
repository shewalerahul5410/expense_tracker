class ExpenseModel {
  String? id;
  String title;
  double amount;
  String category;
  DateTime date;

  ExpenseModel({
    this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
  });

  // convert object into map for database
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'amount': amount,
      'category': category,
      'date': date.toIso8601String(),
    };
  }

  // convert map to object
  factory ExpenseModel.fromMap(Map<String, dynamic> map, {String? id}) {
    return ExpenseModel(
      id: id ?? map['id'],
      title: map['title']?.toString() ?? '',
      amount: (map['amount'] is num) ? (map['amount'] as num).toDouble() : 0.0,
      category: map['category']?.toString() ?? 'Other',
      date: _parseDate(map['date']),
    );
  }

  static DateTime _parseDate(dynamic date) {
    if (date == null) return DateTime.now();
    if (date is DateTime) return date;
    if (date is String) return DateTime.tryParse(date) ?? DateTime.now();
    return DateTime.now();
  }
  }