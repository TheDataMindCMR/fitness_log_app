class UserGoal{
  final String userId;
  final double target;

  UserGoal({
    required this.userId,
    required this.target,
  });
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'target': target,
    };
  }
  factory UserGoal.fromMap(Map<String, dynamic> map) {
    return UserGoal(
      userId: map['userId'] as String,
      target: map['target'] as double,
    );
  }
}