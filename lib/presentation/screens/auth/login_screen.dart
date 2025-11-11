import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/storage_service.dart';
import '../../../config/locator.dart';
import '../../../data/models/device_model.dart';
import '../../../data/repositories/device_repository.dart'; // contains sl

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool loading = false;
  final _auth = FirebaseAuth.instance;
  final _googleSignIn = GoogleSignIn();
  final _storage = sl<StorageService>(); // ✅ use sl instead of locator

  Future<void> _signInWithGoogle() async {
    try {
      setState(() => loading = true);

      // 1️⃣ Google Sign-In
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return;

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // 2️⃣ Firebase Auth
      await _auth.signInWithCredential(credential);

      // 3️⃣ Register Device (API call)
      final deviceRepo = sl<DeviceRepository>();
      final response = await deviceRepo.registerDevice(DeviceRegisterRequest(
        deviceModel: "RMX3521",
        deviceFingerprint: "realme/RMX3521/RE54E2L1:13/RKQ1.211119.001",
        deviceBrand: "realme",
        deviceId: "RE54E2L1",
        deviceName: "RMX3521_11_C.10",
        deviceManufacturer: "realme",
        deviceProduct: "RMX3521",
        deviceSerialNumber: "unknown",
      ));

      // 4️⃣ Save visitorToken locally
      await _storage.saveVisitorToken(response.visitorToken);

      // 5️⃣ Navigate to home
      if (mounted) {
        print("✅ Navigating to /home with token: ${response.visitorToken}");
        Navigator.pushReplacementNamed(
          context,
          '/home',
          arguments: {'visitorToken': response.visitorToken},
        );
      }
    } on PlatformException catch (e) {
      debugPrint("PlatformException: ${e.code} — ${e.message}");
      debugPrint("Details: ${e.details}");
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Platform error: ${e.message}")));
    } catch (e, stack) {
      debugPrint("Error during sign-in: $e");
      debugPrint(stack.toString());
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      setState(() => loading = false);
    }
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset("assets/logo.jpeg", height: 100),
              const SizedBox(height: 40),
              const Text(
                "Welcome to MyTravaly",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 60),
              loading
                  ? const CircularProgressIndicator(color: AppColors.primary)
                  : ElevatedButton.icon(
                onPressed: _signInWithGoogle,
                icon: Image.asset(
                  "assets/google.jpg",
                  height: 24,
                ),
                label: const Text("Sign in with Google"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black87,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: Colors.grey),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
