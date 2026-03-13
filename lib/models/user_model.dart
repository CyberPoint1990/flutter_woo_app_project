class UserModel {

  final String token;
  final int id;
  final String name;
  final String email;
  final String? image;

  UserModel({
    required this.token,
    required this.id,
    required this.name,
    required this.email,
    this.image,
  });

  /// ================= FROM JSON =================
  factory UserModel.fromJson(Map<String, dynamic> json) {

    final user = json['user'] ?? {};

    return UserModel(

      token: json['token'] ?? "",

      id: user['id'] ?? 0,

      name: user['name'] ?? "",

      email: user['email'] ?? "",

      image: user['image'],
    );
  }


  /// ================= FIRST NAME =================
  String get firstName {

    if (name.trim().isEmpty) return "";

    return name.split(" ").first;
  }


  /// ================= LAST NAME =================
  String get lastName {

    final parts = name.trim().split(" ");

    if (parts.length < 2) return "";

    return parts.sublist(1).join(" ");
  }


  /// ================= COPY WITH =================
  UserModel copyWith({
    String? token,
    int? id,
    String? name,
    String? email,
    String? image,
  }) {

    return UserModel(
      token: token ?? this.token,
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      image: image ?? this.image,
    );
  }


  /// ================= TO JSON =================
  Map<String, dynamic> toJson() {

    return {
      "token": token,
      "user": {
        "id": id,
        "name": name,
        "email": email,
        "image": image,
      }
    };
  }

}