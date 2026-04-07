class Party {
  String? id;
  String name;
  String? phone;
  String? address;
  double balance;

  Party({
    this.id,
    required this.name,
    this.phone,
    this.address,
    this.balance = 0.0,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'address': address,
      'balance': balance,
    };
  }

  factory Party.fromJson(Map<String, dynamic> json) {
    return Party(
      id: json['id'],
      name: json['name'] ?? '',
      phone: json['phone'],
      address: json['address'],
      balance: (json['balance'] ?? 0.0).toDouble(),
    );
  }
}
