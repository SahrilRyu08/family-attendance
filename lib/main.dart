
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/network/api_client.dart';

import 'features/authentication/data/repositories/auth_repository.dart';
import 'features/authentication/presentation/viewmodels/auth_viewmodel.dart';
import 'features/authentication/presentation/views/login_screen.dart';
import 'features/dashboard/presentation/views/dashboard_screen.dart';
import 'features/members/data/repositories/member_repository.dart';
import 'features/members/presentation/viewmodels/member_viewmodel.dart';


void main() {
  final apiClient = ApiClient();
  final authRepository = AuthRepository(apiClient);
  final memberRepository = MemberRepository(apiClient);

  runApp(
      MultiProvider(
        providers: [
          Provider<ApiClient>.value(value: apiClient),

          Provider<AuthRepository>.value(
            value: authRepository,
          ),

          Provider<MemberRepository>.value(
            value: memberRepository,
          ),

          ChangeNotifierProvider(
            create: (_) => AuthViewModel(authRepository),
          ),

          ChangeNotifierProvider(
            create: (_) => MemberViewModel(memberRepository),
          ),
        ],
        child: const FamilyAttendanceApp(),
      )
  );
}

class FamilyAttendanceApp extends StatelessWidget {
  const FamilyAttendanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Family Attendance',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
        ),
        useMaterial3: true,
      ),
      home: Consumer<AuthViewModel>(
        builder: (context, authViewModel, child) {
          if (authViewModel.isAuthenticated) {
            return const DashboardScreen();
          }

          return const LoginScreen();
        },
      ),
    );
  }
}
