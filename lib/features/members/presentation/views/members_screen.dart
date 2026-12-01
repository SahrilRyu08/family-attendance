import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/member.dart';
import '../viewmodels/member_viewmodel.dart';
import 'member_form_dialog.dart';

class MembersScreen extends StatefulWidget {
  const MembersScreen({super.key});

  @override
  State<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends State<MembersScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<MemberViewModel>().loadMembers();
      }
    });
  }

  Future<void> _openForm({Member? member}) async {
    final formData = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => MemberFormDialog(member: member),
    );

    if (!mounted || formData == null) return;

    final viewModel = context.read<MemberViewModel>();

    final success = member == null
        ? await viewModel.createMember(
      familyId: formData['familyId']!,
      memberNumber: formData['memberNumber']!,
      fullName: formData['fullName']!,
    )
        : await viewModel.updateMember(
      id: member.id,
      familyId: formData['familyId']!,
      memberNumber: formData['memberNumber']!,
      fullName: formData['fullName']!,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? member == null
              ? 'Anggota berhasil ditambahkan.'
              : 'Data anggota berhasil diperbarui.'
              : viewModel.errorMessage ?? 'Operasi gagal.',
        ),
      ),
    );
  }

  Future<void> _confirmDelete(Member member) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Anggota'),
        content: Text(
          'Apakah Anda yakin ingin menghapus ${member.fullName}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;

    final viewModel = context.read<MemberViewModel>();
    final success = await viewModel.deleteMember(member.id);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Anggota berhasil dihapus.'
              : viewModel.errorMessage ?? 'Gagal menghapus anggota.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manajemen Anggota'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.person_add),
        label: const Text('Tambah Anggota'),
      ),
      body: Consumer<MemberViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isLoading && viewModel.members.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (viewModel.errorMessage != null &&
              viewModel.members.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      viewModel.errorMessage!,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: viewModel.loadMembers,
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (viewModel.members.isEmpty) {
            return const Center(
              child: Text('Belum ada data anggota.'),
            );
          }

          return RefreshIndicator(
            onRefresh: viewModel.loadMembers,
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
              itemCount: viewModel.members.length,
              separatorBuilder: (_, _) =>
              const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final member = viewModel.members[index];

                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text(
                        member.fullName.isNotEmpty
                            ? member.fullName[0].toUpperCase()
                            : '?',
                      ),
                    ),
                    title: Text(member.fullName),
                    subtitle: Text(
                      '${member.memberNumber} • ${member.status}',
                    ),
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'edit') {
                          _openForm(member: member);
                        } else if (value == 'delete') {
                          _confirmDelete(member);
                        }
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(
                          value: 'edit',
                          child: Text('Edit'),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Text('Hapus'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}