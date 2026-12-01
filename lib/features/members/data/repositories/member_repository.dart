import '../../../../core/network/api_client.dart';
import '../models/member.dart';

class MemberRepository {
  final ApiClient _apiClient;

  MemberRepository(this._apiClient);

  Future<List<Member>> getMembers() async {
    final response = await _apiClient.get('/members');

    final data = response as List<dynamic>;

    return data
        .map(
          (item) => Member.fromJson(
        item as Map<String, dynamic>,
      ),
    )
        .toList();
  }

  Future<Member> createMember({
    required String familyId,
    required String memberNumber,
    required String fullName,
  }) async {
    final response = await _apiClient.post(
      '/members',
      body: {
        'familyId': familyId,
        'memberNumber': memberNumber,
        'fullName': fullName,
      },
    );

    return Member.fromJson(
      response as Map<String, dynamic>,
    );
  }

  Future<Member> updateMember({
    required String id,
    required String familyId,
    required String memberNumber,
    required String fullName,
  }) async {
    final response = await _apiClient.put(
      '/members/$id',
      {
        'familyId': familyId,
        'memberNumber': memberNumber,
        'fullName': fullName,
      },
    );

    return Member.fromJson(
      response as Map<String, dynamic>,
    );
  }

  Future<void> deleteMember(String id) async {
    await _apiClient.delete('/members/$id');
  }
}