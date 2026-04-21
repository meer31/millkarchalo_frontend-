import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'router.dart';
import 'core/api.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Check if the user is already logged in
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('token');
  final role = prefs.getString('user_role');

  String initialRoute = AppRoutes.welcome;

  if (token != null && token.isNotEmpty && role != null && role.isNotEmpty) {
    // If token exists, set it for the API and go to the appropriate dashboard
    Api.setToken(token);
    if (role == 'driver') {
      initialRoute = AppRoutes.driverDashboard;
    } else {
      initialRoute = AppRoutes.passengerDashboard;
    }
  }

  runApp(MilKarChaloApp(initialRoute: initialRoute));
}

class MilKarChaloApp extends StatelessWidget {
  const MilKarChaloApp({super.key, required this.initialRoute});

  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MilKar Chalo',
      debugShowCheckedModeBanner: false,
      onGenerateRoute: generateRoute,  
      initialRoute: initialRoute,
    );
  }
}
