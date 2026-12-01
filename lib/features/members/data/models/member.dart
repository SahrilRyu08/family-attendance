class Member {
  final String id;
  final String familyId;
  final String memberNumber;
  final String fullName;
  final String status;

  const Member({
    required this.id,
    required this.familyId,
    required this.memberNumber,
    required this.fullName,
    required this.status,
  });

  factory Member.fromJson(Map<String, dynamic> json) {
    return Member(
      id: json['id']?.toString() ?? '',
      familyId: json['familyId']?.toString() ?? '',
      memberNumber: json['memberNumber']?.toString() ?? '',
      fullName: json['fullName']?.toString() ?? '',
      status: json['status']?.toString() ?? 'ACTIVE',
    );
  }
}