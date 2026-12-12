
import 'package:material_ui/material_ui.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/app_theme.dart';
import 'screens/auth/login_screen.dart';
import 'driver/driver_home_screen.dart';
import 'admin/admin_dashboard_screen.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final preferences =
      await SharedPreferences.getInstance();

  final savedTheme =
      preferences.getBool('isDarkMode') ?? true;

  runApp(
    ChargeSpotApp(
      initialDarkMode: savedTheme,
    ),
  );
}

class ChargeSpotApp extends StatefulWidget {
  final bool initialDarkMode;

  const ChargeSpotApp({
    super.key,
    this.initialDarkMode = true,
  });

  static ChargeSpotAppState of(BuildContext context) {
    return context.findAncestorStateOfType<
        ChargeSpotAppState>()!;
  }

  @override
  State<ChargeSpotApp> createState() =>
      ChargeSpotAppState();
}

class ChargeSpotAppState extends State<ChargeSpotApp> {
  late bool isDarkMode;

  @override
  void initState() {
    super.initState();
    isDarkMode = widget.initialDarkMode;
  }

  Future<void> toggleTheme() async {
    setState(() {
      isDarkMode = !isDarkMode;
    });

    final preferences =
        await SharedPreferences.getInstance();

    await preferences.setBool(
      'isDarkMode',
      isDarkMode,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ChargeSpot',
      debugShowCheckedModeBanner: false,

      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,

      themeMode: isDarkMode
          ? ThemeMode.dark
          : ThemeMode.light,

      themeAnimationDuration:
          const Duration(milliseconds: 300),

      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),

        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(),
              ),
            );
          }

          if (snapshot.hasError) {
            return const Scaffold(
              body: Center(
                child: Text(
                  'Unable to verify your session.',
                ),
              ),
            );
          }

          final user = snapshot.data;

          if (user == null) {
            return LoginScreen(
              onToggleTheme: toggleTheme,
            );
          }

          return StreamBuilder<
              DocumentSnapshot<Map<String, dynamic>>>(
            key: ValueKey(user.uid),

            stream: FirebaseFirestore.instance
                .collection('users')
                .doc(user.uid)
                .snapshots(),

            builder: (context, roleSnapshot) {
              if (roleSnapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              final data = roleSnapshot.data?.data();

              if (roleSnapshot.hasError || data == null) {
                return const AccountAccessScreen(
                  message: 'Unable to load your account.',
                );
              }

              final role = data['role'];
debugPrint('ACCOUNT ROLE: $role');
              if (role == 'admin') {
                return const AdminDashboardScreen();
              }

              if (role == 'driver') {
                return const DriverHomeScreen();
              }

              return const AccountAccessScreen(
                message: 'Invalid account role.',
              );
            },
          );
        },
      ),
    );
  }
}

class AccountAccessScreen extends StatelessWidget {
  final String message;

  const AccountAccessScreen({
    super.key,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.lock_outline,
              size: 60,
            ),
            const SizedBox(height: 16),
            Text(message),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                await FirebaseAuth.instance.signOut();
              },
              child: const Text('Back to Login'),
            ),
          ],
        ),
      ),
    );
  }
}
