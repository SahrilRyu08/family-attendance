import 'package:flutter/foundation.dart';

import '../../../../core/network/api_client.dart';
import '../../data/models/member.dart';
import '../../data/repositories/member_repository.dart';

class MemberViewModel extends ChangeNotifier {
  final MemberRepository _repository;

  MemberViewModel(this._repository);

  List<Member> _members = [];

  bool _isLoading = false;
  String? _errorMessage;

  List<Member> get members => _members;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadMembers() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _members = await _repository.getMembers();
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (e) {
      _errorMessage = 'Gagal memuat data anggota.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createMember({
    required String familyId,
    required String memberNumber,
    required String fullName,
  }) async {
    try {
      await _repository.createMember(
        familyId: familyId,
        memberNumber: memberNumber,
        fullName: fullName,
      );

      await loadMembers();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (e) {
      _errorMessage = 'Gagal menambahkan anggota.';
    }

    notifyListeners();
    return false;
  }

  Future<bool> updateMember({
    required String id,
    required String familyId,
    required String memberNumber,
    required String fullName,
  }) async {
    try {
      await _repository.updateMember(
        id: id,
        familyId: familyId,
        memberNumber: memberNumber,
        fullName: fullName,
      );

      await loadMembers();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (e) {
      _errorMessage = 'Gagal memperbarui anggota.';
    }

    notifyListeners();
    return false;
  }

  Future<bool> deleteMember(String id) async {
    try {
      await _repository.deleteMember(id);
      await loadMembers();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (e) {
      _errorMessage = 'Gagal menghapus anggota.';
    }

    notifyListeners();
    return false;
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}