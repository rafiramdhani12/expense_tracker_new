class ExpenseModel {
  final int id;
  final String title;
  final String subtitle;
  final int nominal;
  final List<String> image;
  final DateTime date;
  final int userId;
  final int categoryId;
  final int walletId;
  final String? walletName; // Opsional jika nanti pakai JOIN di backend

  ExpenseModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.nominal,
    required this.image,
    required this.date,
    required this.userId,
    required this.categoryId,
    required this.walletId,
    this.walletName,
  });

  factory ExpenseModel.fromJson(Map<String, dynamic> json) {
    return ExpenseModel(
      id: json['id'] as int,
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      nominal: json['nominal'] as int? ?? 0,
      // Wajib pakai List<String>.from agar tidak error List<dynamic> saat runtime
      image: json['image'] != null
          ? List<String>.from(json['image'])
          : [],
      date: json['date'] != null
          ? DateTime.parse(json['date'].toString())
          : DateTime.now(),
      userId: json['user_id'] ?? json['userId'],
      categoryId: json['category_id'] ?? json['categoryId'],
      walletId: json['wallet_id'] ?? json['walletId'],
      walletName: json['wallet_name'] ?? json['walletName'],
    );
  }

  // Dipakai saat mengirim data pengeluaran baru ke endpoint POST /api/expenses
  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'subtitle': subtitle,
      'nominal': nominal,
      'image': image,
      'user_id': userId,
      'category_id': categoryId,
      'wallet_id': walletId,
    };
  }
}