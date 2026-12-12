// A registered account, saved on the device.
// LIMITATION: the password is stored as plain text (see README).
class UserAccount {
  final String id; // unique, used to store this user's personal data
  final String name;
  final String email; // always saved in lower case
  final String password;

  const UserAccount({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
  });

  factory UserAccount.fromJson(Map<String, dynamic> json) {
    return UserAccount(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      password: json['password'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'email': email, 'password': password};
  }
}
