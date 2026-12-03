import 'package:hive/hive.dart';
import 'package:finora/data/models/goal/goal_contribution_model.dart';

part 'savings_goal_model.g.dart';

@HiveType(typeId: 12)
class SavingsGoalModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  double targetAmount;

  @HiveField(3)
  DateTime? targetDate;

  @HiveField(4)
  int iconIndex;

  @HiveField(5)
  int color;

  @HiveField(6)
  String? linkedAccountId;

  @HiveField(7)
  List<GoalContributionModel> contributions;

  @HiveField(8)
  DateTime createdAt;

  @HiveField(9)
  bool isCompleted;

  SavingsGoalModel({
    required this.id,
    required this.title,
    required this.targetAmount,
    this.targetDate,
    required this.iconIndex,
    required this.color,
    this.linkedAccountId,
    List<GoalContributionModel>? contributions,
    DateTime? createdAt,
    this.isCompleted = false,
  })  : contributions = contributions ?? [],
        createdAt = createdAt ?? DateTime.now();

  double get savedAmount => contributions.fold<double>(
        0.0,
        (sum, item) => sum + item.amount,
      );

  double get remainingAmount {
    final rem = targetAmount - savedAmount;
    return rem > 0 ? rem : 0.0;
  }

  double get progress {
    if (targetAmount <= 0) return 0.0;
    return (savedAmount / targetAmount).clamp(0.0, 1.0);
  }

  /// Highest milestone crossed: 0, 25, 50, 75, or 100.
  int get milestoneReached {
    final pct = progress * 100;
    if (pct >= 100) return 100;
    if (pct >= 75) return 75;
    if (pct >= 50) return 50;
    if (pct >= 25) return 25;
    return 0;
  }

  SavingsGoalModel copyWith({
    String? id,
    String? title,
    double? targetAmount,
    DateTime? targetDate,
    bool clearTargetDate = false,
    int? iconIndex,
    int? color,
    String? linkedAccountId,
    bool clearLinkedAccountId = false,
    List<GoalContributionModel>? contributions,
    DateTime? createdAt,
    bool? isCompleted,
  }) {
    return SavingsGoalModel(
      id: id ?? this.id,
      title: title ?? this.title,
      targetAmount: targetAmount ?? this.targetAmount,
      targetDate: clearTargetDate ? null : (targetDate ?? this.targetDate),
      iconIndex: iconIndex ?? this.iconIndex,
      color: color ?? this.color,
      linkedAccountId: clearLinkedAccountId
          ? null
          : (linkedAccountId ?? this.linkedAccountId),
      contributions: contributions ?? List.of(this.contributions),
      createdAt: createdAt ?? this.createdAt,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
