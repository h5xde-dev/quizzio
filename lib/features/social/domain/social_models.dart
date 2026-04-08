class LeaderboardEntry {
  const LeaderboardEntry({
    required this.userId,
    required this.nickname,
    required this.rating,
    required this.wins,
  });

  final String userId;
  final String nickname;
  final int rating;
  final int wins;
}

class Clan {
  const Clan({
    required this.id,
    required this.name,
    required this.tag,
    required this.rating,
    required this.memberCount,
  });

  final String id;
  final String name;
  final String tag;
  final int rating;
  final int memberCount;
}
