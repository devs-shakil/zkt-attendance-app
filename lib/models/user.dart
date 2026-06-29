class User {
  final int uid;
  final String name;
  final String cardNo;
  final String userId;
  final int? role;

  const User({
    required this.uid,
    required this.name,
    required this.cardNo,
    required this.userId,
    this.role,
  });

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'name': name,
        'cardNo': cardNo,
        'userId': userId,
        'role': role,
      };

  factory User.fromMap(Map<String, dynamic> map) => User(
        uid: map['uid'] as int,
        name: map['name'] as String,
        cardNo: map['cardNo'] as String,
        userId: map['userId'] as String,
        role: map['role'] as int?,
      );
}
