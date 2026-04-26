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
      title: map['title'] ?? '',
      amount: (map['amount'] as num).toDouble(),
      category: map['category'] ?? 'Other',
      date: map['date'] is String ? DateTime.parse(map['date']) : map['date'],
    );
  }
}