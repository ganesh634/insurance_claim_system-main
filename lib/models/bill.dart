class Bill {
  final String id;
  final String title;
  final double amount;
  final DateTime date;

  Bill({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
  });

  Bill copyWith({
    String? title,
    double? amount,
    DateTime? date,
  }) {
    return Bill(
      id: id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      date: date ?? this.date,
    );
  }
}
