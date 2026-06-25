class Settlement {
  final String fromUser;
  final String toUser;
  final double amount;

  Settlement({
    required this.fromUser,
    required this.toUser,
    required this.amount,
  });

  Map<String, dynamic> toMap() {
    return {
      'fromUser': fromUser,
      'toUser': toUser,
      'amount': amount,
    };
  }

  factory Settlement.fromMap(Map<String, dynamic> map) {
    return Settlement(
      fromUser: map['fromUser'] ?? '',
      toUser: map['toUser'] ?? '',
      amount: (map['amount'] as num).toDouble(),
    );
  }
}
