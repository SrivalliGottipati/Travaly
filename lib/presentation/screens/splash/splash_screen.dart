// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import '../../../core/constants/app_colors.dart';
// import '../../../core/constants/app_strings.dart';
//
// class SplashScreen extends StatefulWidget {
//   const SplashScreen({super.key});
//
//   @override
//   State<SplashScreen> createState() => _SplashScreenState();
// }
//
// class _SplashScreenState extends State<SplashScreen> {
//   @override
//   void initState() {
//     super.initState();
//     Timer(const Duration(seconds: 3), _navigate);
//   }
//
//   void _navigate() {
//     final user = FirebaseAuth.instance.currentUser;
//
//     if (!mounted) return;
//
//     if (user != null) {
//       Navigator.pushReplacementNamed(context, '/home');
//     } else {
//       Navigator.pushReplacementNamed(context, '/login');
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.primary,
//       body: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             const Icon(Icons.hotel_rounded, size: 80, color: AppColors.accent),
//             const SizedBox(height: 20),
//             Text(
//               AppStrings.appName,
//               style: Theme.of(context).textTheme.headlineMedium?.copyWith(
//                 color: AppColors.accent,
//                 fontWeight: FontWeight.bold,
//                 letterSpacing: 1.5,
//               ),
//             ),
//             const SizedBox(height: 10),
//             Text(
//               AppStrings.splashTitle,
//               style: Theme.of(context).textTheme.bodyMedium?.copyWith(
//                 color: Colors.white70,
//                 fontSize: 14,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }


import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/services/storage_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final _storage = StorageService();

  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 2), _checkAuthAndNavigate);
  }

  Future<void> _checkAuthAndNavigate() async {
    print("🌀 SplashScreen: Checking auth and visitor token...");
    final user = FirebaseAuth.instance.currentUser;
    final visitorToken = await _storage.getVisitorToken();
    print("👤 Firebase user: ${user?.email ?? 'none'}");
    print("🪪 visitorToken: ${visitorToken ?? 'null'}");

    if (!mounted) return;

    if (user != null && visitorToken != null && visitorToken.isNotEmpty) {
      print("✅ Found valid user + token → navigating to /home");
      Navigator.pushReplacementNamed(
        context,
        '/home',
        arguments: {'visitorToken': visitorToken},
      );
    } else {
      print("⚠️ No token or user → navigating to /login");
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.hotel_rounded, size: 80, color: AppColors.accent),
            const SizedBox(height: 20),
            Text(
              AppStrings.appName,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: AppColors.accent,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              AppStrings.splashTitle,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
