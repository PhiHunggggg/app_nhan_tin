import 'package:flutter/material.dart';
import 'services/auth_service.dart';
import '../view/login_screen.dart';
import '../view/contact_list_screen.dart';
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final authService = AuthService();
  final isLoggedIn = await authService.isLoggedIn();
  final userId = await authService.getLoggedInUserId();

  runApp(MyApp(
    isLoggedIn: isLoggedIn,
    userId: userId,
  ));
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;
  final String? userId;

  const MyApp({
    super.key,
    required this.isLoggedIn,
    required this.userId,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Chat App',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: isLoggedIn && userId != null
          ? ContactListScreen(currentUserId: userId!)
          : const LoginScreen(),
    );
  }
}

