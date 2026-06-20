class AppTransaction {
  final String id;
  final String senderId;
  final String receiverId;
  final int amount;
  final DateTime date;
  final String status;

  AppTransaction({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.amount,
    required this.date,
    required this.status,
  });

  factory AppTransaction.fromJson(Map<String, dynamic> json) {
    return AppTransaction(
      id: json['id'] ?? '',
      senderId: json['senderId'] ?? '',
      receiverId: json['receiverId'] ?? '',
      amount: json['amount'] ?? 0,
      date: DateTime.parse(json['date']),
      status: json['status'] ?? '',
    );
  }

  bool isSentBy(String currentUserId) => senderId == currentUserId;
}