class AppTransaction {
  final int? id;
  final String title;
  final double amount;
  final String date;
  final String category;
  final String type;

  AppTransaction({this.id, required this.title, required this.amount, required this.date, required this.category, required this.type});

  Map<String, dynamic> toMap() => {'id': id, 'title': title, 'amount': amount, 'date': date, 'category': category, 'type': type};

  factory AppTransaction.fromMap(Map<String, dynamic> map) => AppTransaction(id: map['id'], title: map['title'], amount: map['amount'], date: map['date'], category: map['category'], type: map['type']);
}
