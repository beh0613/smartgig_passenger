class User {
  final String id;
  final String email;
  final String name;

  User({
    required this.id,
    required this.email,
    required this.name,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      // Supabase often returns 'user_id' in your passengers table
      id: (json['user_id'] ?? json['id'] ?? '').toString(),
      email: json['email']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Passenger',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'user_id': id,
      'email': email,
      'name': name,
    };
  }
}