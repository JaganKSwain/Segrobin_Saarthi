import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../models/app_user.dart';
import '../../models/user_role.dart';
import '../../main.dart'; // Contains MainNavigation for household
import '../dashboards/state_dashboard.dart';
import '../dashboards/district_dashboard.dart';
import '../dashboards/block_dashboard.dart';
import 'login_screen.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);

    return StreamBuilder<AppUser?>(
      stream: authService.userChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasData) {
          final user = snapshot.data!;
          switch (user.role) {
            case UserRole.stateDepartment:
              return const StateDashboard();
            case UserRole.districtDepartment:
              return const DistrictDashboard();
            case UserRole.blockMunicipality:
            case UserRole.blockDepartment:
              return const BlockDashboard();
            case UserRole.household:
              return const MainNavigation();
            default:
              return const LoginScreen();
          }
        } else {
          return const LoginScreen();
        }
      },
    );
  }
}
