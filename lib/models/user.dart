class User {
  String? id;  // Optional ID from Firestore (auto-generated document ID)
  String name;  // User's full name
  String email;  // User's email (used for login)
  String phone;  // User's phone number
  String password;  // User's password (stored as plain text or hashed)

  User({
    this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.password,
  });

  // Factory constructor to create a User from a Firestore map
  factory User.fromMap(Map<String, dynamic> map, [String? id]) {
    return User(
      id: id,
      name: map['name'] ?? '',  // Default to empty string if null
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      password: map['password'] ?? '',
    );
  }

  // Method to convert User to a map for Firestore storage
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'password': password,
    };
  }
}