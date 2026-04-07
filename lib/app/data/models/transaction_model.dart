import 'package:cloud_firestore/cloud_firestore.dart';

class TransactionModel {
  String? id;
  DateTime date;
  String partyId;
  String partyName;
  double amount;
  String type; // Sales, Purchase, Payment In, Payment Out, Work Credit
  String? description;

  TransactionModel({
    this.id,
    required this.date,
    required this.partyId,
    required this.partyName,
    required this.amount,
    required this.type,
    this.description,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': Timestamp.fromDate(date),
      'partyId': partyId,
      'partyName': partyName,
      'amount': amount,
      'type': type,
      'description': description,
    };
  }

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'],
      date: (json['date'] as Timestamp).toDate(),
      partyId: json['partyId'] ?? '',
      partyName: json['partyName'] ?? '',
      amount: (json['amount'] ?? 0.0).toDouble(),
      type: json['type'] ?? '',
      description: json['description'],
    );
  }
}
