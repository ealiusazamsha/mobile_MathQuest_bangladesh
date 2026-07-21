/// Local student profile (SRS 17, 26.1). Contains no sensitive personal data.
class StudentProfile {
  const StudentProfile({
    required this.id,
    required this.nickname,
    required this.avatarIndex,
    required this.preferredLanguage,
    required this.createdAt,
    required this.lastActiveAt,
    this.currentChapterId = 'chapter_01',
    this.totalCoins = 0,
    this.totalXp = 0,
    this.useBanglaDigits = true,
  });

  factory StudentProfile.fromMap(Map<String, dynamic> map) => StudentProfile(
        id: map['id'] as String,
        nickname: map['nickname'] as String,
        avatarIndex: map['avatar_index'] as int? ?? 0,
        preferredLanguage: map['preferred_language'] as String? ?? 'bn',
        createdAt:
            DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
        lastActiveAt:
            DateTime.fromMillisecondsSinceEpoch(map['last_active_at'] as int),
        currentChapterId: map['current_chapter_id'] as String? ?? 'chapter_01',
        totalCoins: map['total_coins'] as int? ?? 0,
        totalXp: map['total_xp'] as int? ?? 0,
        useBanglaDigits: (map['use_bangla_digits'] as int? ?? 1) == 1,
      );

  final String id;
  final String nickname;
  final int avatarIndex;
  final String preferredLanguage;
  final DateTime createdAt;
  final DateTime lastActiveAt;
  final String currentChapterId;
  final int totalCoins;
  final int totalXp;
  final bool useBanglaDigits;

  int get level => 1 + totalXp ~/ 200;

  StudentProfile copyWith({
    String? nickname,
    int? avatarIndex,
    String? preferredLanguage,
    DateTime? lastActiveAt,
    String? currentChapterId,
    int? totalCoins,
    int? totalXp,
    bool? useBanglaDigits,
  }) =>
      StudentProfile(
        id: id,
        nickname: nickname ?? this.nickname,
        avatarIndex: avatarIndex ?? this.avatarIndex,
        preferredLanguage: preferredLanguage ?? this.preferredLanguage,
        createdAt: createdAt,
        lastActiveAt: lastActiveAt ?? this.lastActiveAt,
        currentChapterId: currentChapterId ?? this.currentChapterId,
        totalCoins: totalCoins ?? this.totalCoins,
        totalXp: totalXp ?? this.totalXp,
        useBanglaDigits: useBanglaDigits ?? this.useBanglaDigits,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'nickname': nickname,
        'avatar_index': avatarIndex,
        'preferred_language': preferredLanguage,
        'created_at': createdAt.millisecondsSinceEpoch,
        'last_active_at': lastActiveAt.millisecondsSinceEpoch,
        'current_chapter_id': currentChapterId,
        'total_coins': totalCoins,
        'total_xp': totalXp,
        'use_bangla_digits': useBanglaDigits ? 1 : 0,
      };
}
