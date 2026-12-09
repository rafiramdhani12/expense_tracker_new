class WalletModel {
  final int id;
  final String name;
  // final int balance;
  final int userId;

  WalletModel({
    required this.id,
    required this.name,
    // required this.balance,
    required this.userId,
  });

  factory WalletModel.fromJson(Map<String, dynamic> json) {
    return WalletModel(
      id: json['id'],
      name: json['name'],
      // balance: json['balance'],
      // Fallback kalau nama kolom di backend berubah jadi snake_case
      userId: json['userId'] ?? json['user_id'], 
    );
  }
}