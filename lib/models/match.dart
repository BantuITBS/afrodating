// lib/models/match.dart
class Match {
  final String id;
  final List<String> userIds;
  final DateTime matchedAt;
  final double matchPercentage;
  final List<String> commonInterests;
  final MatchStatus status;
  final DateTime? lastInteraction;
  final int messageCount;
  final Map<String, dynamic>? metadata;

  Match({
    required this.id,
    required this.userIds,
    required this.matchedAt,
    required this.matchPercentage,
    this.commonInterests = const [],
    this.status = MatchStatus.pending,
    this.lastInteraction,
    this.messageCount = 0,
    this.metadata,
  });

  factory Match.fromJson(Map<String, dynamic> json) {
    return Match(
      id: json['id'] as String,
      userIds: (json['userIds'] as List<dynamic>).cast<String>(),
      matchedAt: DateTime.parse(json['matchedAt'] as String),
      matchPercentage: (json['matchPercentage'] as num).toDouble(),
      commonInterests: (json['commonInterests'] as List<dynamic>?)?.cast<String>() ?? [],
      status: MatchStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => MatchStatus.pending,
      ),
      lastInteraction: json['lastInteraction'] != null
          ? DateTime.parse(json['lastInteraction'] as String)
          : null,
      messageCount: json['messageCount'] as int? ?? 0,
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userIds': userIds,
      'matchedAt': matchedAt.toIso8601String(),
      'matchPercentage': matchPercentage,
      'commonInterests': commonInterests,
      'status': status.name,
      'lastInteraction': lastInteraction?.toIso8601String(),
      'messageCount': messageCount,
      'metadata': metadata,
    };
  }

  String getOtherUserId(String currentUserId) {
    return userIds.firstWhere(
      (id) => id != currentUserId,
      orElse: () => userIds.first,
    );
  }

  bool get isMutualMatch => status == MatchStatus.mutual;
  bool get isExpired => status == MatchStatus.expired;
}

enum MatchStatus {
  pending,    // One user liked
  mutual,     // Both users liked each other
  rejected,   // One user rejected
  expired,    // Match expired (time-based)
  blocked,    // Match blocked by one user
}