import 'package:cloud_firestore/cloud_firestore.dart';

class Expense {
  final String expenseId;
  final String groupId;
  final String title;
  final String category;
  final double amount;
  final String paidBy;
  final List<String> splitBetween;
  final String description;
  final DateTime expenseDate;
  final DateTime createdAt;

  Expense({
    required this.expenseId,
    required this.groupId,
    required this.title,
    required this.category,
    required this.amount,
    required this.paidBy,
    required this.splitBetween,
    required this.description,
    required this.expenseDate,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'expenseId': expenseId,
      'groupId': groupId,
      'title': title,
      'category': category,
      'amount': amount,
      'paidBy': paidBy,
      'splitBetween': splitBetween,
      'description': description,
      'expenseDate': expenseDate,
      'createdAt': createdAt,
    };
  }

  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      expenseId: map['expenseId'] ?? '',
      groupId: map['groupId'] ?? '',
      title: map['title'] ?? '',
      category: map['category'] ?? '',
      amount: (map['amount'] as num).toDouble(),
      paidBy: map['paidBy'] ?? '',
      splitBetween: List<String>.from(map['splitBetween'] ?? []),
      description: map['description'] ?? '',
      expenseDate: (map['expenseDate'] as Timestamp).toDate(),
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }
}
