// import 'package:flutter/material.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import '../../../core/constants/app_colors.dart';
// import '../../../core/services/storage_service.dart';
// import '../../../config/locator.dart';
// import '../../widgets/booking_card.dart';
// import '../../../data/models/booking_model.dart';
//
// class ProfileScreen extends StatefulWidget {
//   const ProfileScreen({super.key});
//
//   @override
//   State<ProfileScreen> createState() => _ProfileScreenState();
// }
//
// class _ProfileScreenState extends State<ProfileScreen> {
//   final StorageService _storage = sl<StorageService>();
//   final user = FirebaseAuth.instance.currentUser;
//   List<Booking> bookings = [];
//   bool darkTheme = false;
//
//   @override
//   void initState() {
//     super.initState();
//     _loadBookings();
//   }
//
//   Future<void> _loadBookings() async {
//     try {
//       final stored = await _storage.getBookings();
//       if (stored == null || stored.isEmpty) {
//         setState(() => bookings = []);
//         return;
//       }
//       setState(() {
//         bookings = stored.map<Booking>((e) => Booking.fromJson(e)).toList();
//       });
//     } catch (e) {
//       debugPrint("Error loading bookings: $e");
//       setState(() => bookings = []);
//     }
//   }
//
//   Future<void> _logout() async {
//     await FirebaseAuth.instance.signOut();
//     await _storage.clear();
//     if (mounted) {
//       Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.backgroundLight,
//       appBar: AppBar(
//         title: const Text("My Profile"),
//         actions: [
//           IconButton(
//             icon: Icon(
//               darkTheme ? Icons.light_mode : Icons.dark_mode,
//               color: AppColors.primary,
//             ),
//             onPressed: () {
//               setState(() {
//                 darkTheme = !darkTheme;
//               });
//             },
//           )
//         ],
//       ),
//       body: ListView(
//         padding: const EdgeInsets.all(16),
//         children: [
//           _userCard(),
//           const SizedBox(height: 30),
//           Text(
//             "Booking History",
//             style: Theme.of(context).textTheme.titleMedium?.copyWith(
//               fontWeight: FontWeight.bold,
//               color: AppColors.primary,
//             ),
//           ),
//           const SizedBox(height: 12),
//           bookings.isEmpty
//               ? const Padding(
//             padding: EdgeInsets.symmetric(vertical: 20),
//             child: Center(
//               child: Text(
//                 "No bookings yet.",
//                 style: TextStyle(color: Colors.black54),
//               ),
//             ),
//           )
//               : Column(
//             children: bookings.map((b) => BookingCard(booking: b)).toList(),
//           ),
//           const SizedBox(height: 30),
//           ElevatedButton.icon(
//             onPressed: _logout,
//             icon: const Icon(Icons.logout),
//             label: const Text("Logout"),
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.redAccent,
//               minimumSize: const Size(double.infinity, 50),
//               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _userCard() {
//     final photo = user?.photoURL ??
//         "https://cdn-icons-png.flaticon.com/512/847/847969.png";
//     return Container(
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         color: AppColors.primary,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 10,
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           CircleAvatar(radius: 35, backgroundImage: NetworkImage(photo)),
//           const SizedBox(width: 20),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(user?.displayName ?? "Guest User",
//                     style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
//                 const SizedBox(height: 4),
//                 Text(user?.email ?? "",
//                     style: const TextStyle(color: Colors.black54, fontSize: 14)),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/storage_service.dart';
import '../../../config/locator.dart';
import '../../widgets/booking_card.dart';
import '../../../data/models/booking_model.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final StorageService _storage = sl<StorageService>();
  final user = FirebaseAuth.instance.currentUser;
  List<Booking> bookings = [];
  bool darkTheme = false;

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    try {
      final stored = await _storage.getBookings();
      if (stored == null || stored.isEmpty) {
        setState(() => bookings = []);
        return;
      }
      setState(() {
        bookings = stored.map<Booking>((e) => Booking.fromJson(e)).toList();
      });
    } catch (e) {
      debugPrint("Error loading bookings: $e");
      setState(() => bookings = []);
    }
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    await _storage.clear();
    if (mounted) {
      Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text("My Profile"),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        actions: [
          IconButton(
            icon: Icon(
              darkTheme ? Icons.light_mode : Icons.dark_mode,
              color: AppColors.primary,
            ),
            onPressed: () {
              setState(() {
                darkTheme = !darkTheme;
              });
            },
          )
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _profileHeader(),
          const SizedBox(height: 28),

          Text(
            "Booking History",
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),

          bookings.isEmpty
              ? const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Text("No bookings yet.", style: TextStyle(color: Colors.black54)),
            ),
          )
              : Column(
            children: bookings.map((b) => BookingCard(booking: b)).toList(),
          ),

          const SizedBox(height: 30),

          ElevatedButton.icon(
            onPressed: _logout,
            icon: const Icon(Icons.logout),
            label: const Text("Logout"),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              minimumSize: const Size(double.infinity, 52),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _profileHeader() {
    final photo = user?.photoURL ?? "https://cdn-icons-png.flaticon.com/512/847/847969.png";

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.7),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.4)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              CircleAvatar(radius: 42, backgroundImage: NetworkImage(photo)),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user?.displayName ?? "Guest User",
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      user?.email ?? "No email",
                      style: TextStyle(color: Colors.grey.shade700, fontSize: 14),
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
