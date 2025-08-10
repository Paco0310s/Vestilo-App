class User {
  final int id;
  final String email;
  final String name;
  final String phone;
  final List<String> roles;
  final String token;

  User({required this.id, required this.email, required this.name, required this.phone, required this.roles, required this.token});

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json["id"],
    email: json["email"],
    name: json["name"],
    phone: json["phone"],
    roles: List<String>.from(json["roles"].map((x) => x)),
    token: json["token"],
  );

  Map<String, dynamic> toJson() => {"id": id, "email": email, "name": name, "phone": phone, "roles": List<dynamic>.from(roles.map((x) => x)), "token": token};
}
