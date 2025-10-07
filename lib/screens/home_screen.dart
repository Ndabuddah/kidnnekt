import 'package:flutter/material.dart';
import 'home/guardian_home_screen.dart';
import 'home/school_home_screen.dart';
import 'home/staff_home_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _role = 'guardian';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is String) {
      _role = args;
    }
  }

  @override
  Widget build(BuildContext context) {
    switch (_role) {
      case 'school':
        return const SchoolHomeScreen();
      case 'staff':
        return const StaffHomeScreen();
      case 'guardian':
      default:
        return const GuardianHomeScreen();
    }
  }
}