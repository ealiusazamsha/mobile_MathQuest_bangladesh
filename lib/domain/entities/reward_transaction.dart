/// A single reward grant (SRS 26.6). Rewards are never deducted for
/// incorrect answers (SRS 15).
class RewardTransaction {
  const RewardTransaction({
    required this.id,
    required this.studentId,
    required this.rewardType,
    required this.amount,
    required this.reason,
    required this.sourceId,
    required this.createdAt,
  });

  factory RewardTransaction.fromMap(Map<String, dynamic> map) =>
      RewardTransaction(
        id: map['id'] as String,
        studentId: map['student_id'] as String,
        rewardType: map['reward_type'] as String,
        amount: map['amount'] as int,
        reason: map['reason'] as String,
        sourceId: map['source_id'] as String,
        createdAt:
            DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
      );

  final String id;
  final String studentId;

  /// 'coins' | 'xp' | 'stars' | 'shard' | 'badge'
  final String rewardType;
  final int amount;
  final String reason;
  final String sourceId;
  final DateTime createdAt;

  Map<String, dynamic> toMap() => {
        'id': id,
        'student_id': studentId,
        'reward_type': rewardType,
        'amount': amount,
        'reason': reason,
        'source_id': sourceId,
        'created_at': createdAt.millisecondsSinceEpoch,
      };
}
