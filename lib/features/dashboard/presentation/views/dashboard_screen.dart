
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../authentication/presentation/viewmodels/auth_viewmodel.dart';
import '../../../members/presentation/viewmodels/member_viewmodel.dart';
import '../../../members/presentation/views/members_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthViewModel>().currentUser;


    return Scaffold(
      appBar: AppBar(
        title: const Text('Family Attendance'),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: () {
              context.read<AuthViewModel>().logout();
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              const Icon(
                Icons.account_circle,
                size: 80,
                color: Color(0xFF2E7D32),
              ),
              const SizedBox(height: 20),
              const Text(
                'Welcome!',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                user?.fullName ?? '-',
                style: const TextStyle(fontSize: 20),
              ),
              const SizedBox(height: 8),
              Text(user?.email ?? '-'),
              const SizedBox(height: 8),
              Text(
                'Role: ${user?.roles.join(", ") ?? "-"}',
                style: const TextStyle(
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 28),

              // Menu Manajemen Anggota
              if (user?.roles.contains('FAMILY_ADMIN') ?? false)
                Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.groups,
                      color: Color(0xFF2E7D32),
                    ),
                    title: const Text('Manajemen Anggota'),
                    subtitle: const Text(
                      'Tambah, lihat, ubah, dan hapus anggota keluarga',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const MembersScreen(),
                        ),
                      );
                    },
                  ),
                ),

              const SizedBox(height: 16),

              const Text(
                'Authentication successful.\n'
                    'Dashboard module will be developed next.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
