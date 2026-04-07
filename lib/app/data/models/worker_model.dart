class WorkerModel {
  String? id;
  String name;
  String? phone;
  double balance; // Work Credit - Payment Debit

  WorkerModel({
    this.id,
    required this.name,
    this.phone,
    this.balance = 0.0,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'balance': balance,
    };
  }

  factory WorkerModel.fromJson(Map<String, dynamic> json) {
    return WorkerModel(
      id: json['id'],
      name: json['name'] ?? '',
      phone: json['phone'],
      balance: (json['balance'] ?? 0.0).toDouble(),
    );
  }
}
