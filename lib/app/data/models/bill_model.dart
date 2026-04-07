import 'package:cloud_firestore/cloud_firestore.dart';

class BillItem {
  String? productId; // Link to Product
  String name;
  double quantity;
  double rate;
  double amount;
  String unit;

  BillItem({
    this.productId,
    required this.name,
    required this.quantity,
    required this.rate,
    required this.amount,
    required this.unit,
  });

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'name': name,
      'quantity': quantity,
      'rate': rate,
      'amount': amount,
      'unit': unit,
    };
  }

  factory BillItem.fromJson(Map<String, dynamic> json) {
    return BillItem(
      productId: json['productId'],
      name: json['name'] ?? '',
      quantity: (json['quantity'] ?? 0.0).toDouble(),
      rate: (json['rate'] ?? 0.0).toDouble(),
      amount: (json['amount'] ?? 0.0).toDouble(),
      unit: json['unit'] ?? '',
    );
  }
}

class Bill {
  String? id;
  String billNumber;
  DateTime date;
  String partyId;
  String partyName;
  List<BillItem> items;
  double subTotal;
  double gstPercentage;
  double gstAmount;
  double discount;
  double grandTotal;

  Bill({
    this.id,
    required this.billNumber,
    required this.date,
    required this.partyId,
    required this.partyName,
    required this.items,
    this.subTotal = 0.0,
    this.gstPercentage = 18.0,
    this.gstAmount = 0.0,
    this.discount = 0.0,
    this.grandTotal = 0.0,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'billNumber': billNumber,
      'date': Timestamp.fromDate(date),
      'partyId': partyId,
      'partyName': partyName,
      'items': items.map((i) => i.toJson()).toList(),
      'subTotal': subTotal,
      'gstPercentage': gstPercentage,
      'gstAmount': gstAmount,
      'discount': discount,
      'grandTotal': grandTotal,
    };
  }

  factory Bill.fromJson(Map<String, dynamic> json) {
    return Bill(
      id: json['id'],
      billNumber: json['billNumber'] ?? '',
      date: (json['date'] as Timestamp).toDate(),
      partyId: json['partyId'] ?? '',
      partyName: json['partyName'] ?? '',
      items: (json['items'] as List?)?.map((i) => BillItem.fromJson(i)).toList() ?? [],
      subTotal: (json['subTotal'] ?? 0.0).toDouble(),
      gstPercentage: (json['gstPercentage'] ?? 0.0).toDouble(),
      gstAmount: (json['gstAmount'] ?? 0.0).toDouble(),
      discount: (json['discount'] ?? 0.0).toDouble(),
      grandTotal: (json['grandTotal'] ?? 0.0).toDouble(),
    );
  }
}
