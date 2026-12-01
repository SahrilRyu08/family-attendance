import 'package:flutter/material.dart';

import '../../data/models/member.dart';

class MemberFormDialog extends StatefulWidget {
  final Member? member;

  const MemberFormDialog({
    super.key,
    this.member,
  });

  @override
  State<MemberFormDialog> createState() =>
      _MemberFormDialogState();
}

class _MemberFormDialogState extends State<MemberFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _familyIdController;
  late final TextEditingController _memberNumberController;
  late final TextEditingController _fullNameController;

  @override
  void initState() {
    super.initState();

    final member = widget.member;

    _familyIdController = TextEditingController(
      text: member?.familyId ?? 'FAM-001',
    );

    _memberNumberController = TextEditingController(
      text: member?.memberNumber ?? '',
    );

    _fullNameController = TextEditingController(
      text: member?.fullName ?? '',
    );
  }

  @override
  void dispose() {
    _familyIdController.dispose();
    _memberNumberController.dispose();
    _fullNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.member != null;

    return AlertDialog(
      title: Text(
        isEditing ? 'Edit Anggota' : 'Tambah Anggota',
      ),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _familyIdController,
                decoration: const InputDecoration(
                  labelText: 'Family ID',
                ),
                validator: _requiredValidator,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _memberNumberController,
                decoration: const InputDecoration(
                  labelText: 'Nomor Anggota',
                ),
                validator: _requiredValidator,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _fullNameController,
                decoration: const InputDecoration(
                  labelText: 'Nama Lengkap',
                ),
                validator: _requiredValidator,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) {
              return;
            }

            Navigator.pop(
              context,
              {
                'familyId': _familyIdController.text.trim(),
                'memberNumber':
                _memberNumberController.text.trim(),
                'fullName': _fullNameController.text.trim(),
              },
            );
          },
          child: Text(isEditing ? 'Simpan' : 'Tambah'),
        ),
      ],
    );
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Field wajib diisi';
    }

    return null;
  }
}