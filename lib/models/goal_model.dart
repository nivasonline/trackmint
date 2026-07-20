class GoalModel {
  final int? id;
  final String title;
  final double targetAmount;
  final double savedAmount;

  GoalModel({
    this.id,
    required this.title,
    required this.targetAmount,
    required this.savedAmount,
  });

  double get progressPercentage {
    if (targetAmount <= 0) return 0;
    final ratio = savedAmount / targetAmount;
    return ratio > 1.0 ? 1.0 : ratio;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'targetAmount': targetAmount,
      'savedAmount': savedAmount,
    };
  }

  factory GoalModel.fromMap(Map<String, dynamic> map) {
    return GoalModel(
      id: map['id'],
      title: map['title'],
      targetAmount: (map['targetAmount'] as num).toDouble(),
      savedAmount: (map['savedAmount'] as num).toDouble(),
    );
  }
}
