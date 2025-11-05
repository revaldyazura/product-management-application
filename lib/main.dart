import 'package:flutter/material.dart';
import 'routes/app_routes.dart';
import 'services/auth_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize auth service (checks for stored token and fetches current user)
  await AuthService.instance.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Admin Dashboard',
      initialRoute: AppRoutes.login,
      routes: appRoutes,
      theme: ThemeData(primarySwatch: Colors.orange),
    );
  }
}
