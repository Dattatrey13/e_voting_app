class Election {
  final String id;
  final String title;
  final String description;
  final DateTime startDate;
  final DateTime endDate;
  final String status; // 'active'|'upcoming'|'completed'
  final int totalVotes;

  Election({
    required this.id,
    required this.title,
    required this.description,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.totalVotes,
  });

  bool get isActive => status == 'active';
  bool get isUpcoming => status == 'upcoming';
}

class Candidate {
  final String id;
  final String name;
  final String party;
  final String imageUrl;
  final String description;
  final String electionId;
  int voteCount;

  Candidate({
    required this.id,
    required this.name,
    required this.party,
    required this.imageUrl,
    required this.description,
    required this.electionId,
    this.voteCount = 0,
  });
}
