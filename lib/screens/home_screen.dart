import 'package:flutter/material.dart';
import 'home/guardian_home_screen.dart';
import 'home/school_home_screen.dart';
import 'home/staff_home_screen.dart';
import '../models/user_model.dart';

class HomeScreen extends StatelessWidget {
  final UserRole userRole;
  
  const HomeScreen({Key? key, required this.userRole}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    switch (userRole) {
      case UserRole.school:
        return const SchoolHomeScreen();
      case UserRole.staff:
        return const StaffHomeScreen();
      case UserRole.guardian:
      default:
        return const GuardianHomeScreen();
    }
  }
}