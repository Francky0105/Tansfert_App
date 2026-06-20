class AppUser {
  final String id;
  final String name;
  final String email;
  final int balance;

  AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.balance,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['userId'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      balance: json['balance'] ?? 0,
    );
  }
}