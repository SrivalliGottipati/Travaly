// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:firebase_core/firebase_core.dart'; // ✅ add this
// import 'package:mytravarly_app/presentation/screens/hotel_detail/hotel_detail_screen.dart';
// import 'config/locator.dart' as di;
// import 'config/theme.dart';
//
// // Bloc imports
// import 'presentation/bloc/auth/auth_bloc.dart';
// import 'presentation/bloc/auth/auth_event.dart';
//
// // Screens
// import 'presentation/screens/splash/splash_screen.dart';
// import 'presentation/screens/auth/login_screen.dart';
// import 'presentation/screens/home/home_screen.dart';
// import 'presentation/screens/search/search_screen.dart';
//
// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//
//   // ✅ Initialize Firebase before anything else
//   await Firebase.initializeApp();
//
//   // ✅ Initialize your GetIt dependencies
//   await di.init();
//
//   runApp(const MyTravalyApp());
// }
//
// class MyTravalyApp extends StatelessWidget {
//   const MyTravalyApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return MultiBlocProvider(
//       providers: [
//         BlocProvider<AuthBloc>(
//           create: (_) => di.sl<AuthBloc>()..add(AppStarted()),
//         ),
//       ],
//       child: MaterialApp(
//         title: 'MyTravaly',
//         debugShowCheckedModeBanner: false,
//         theme: AppTheme.lightTheme,
//         darkTheme: AppTheme.darkTheme,
//         routes: {
//           '/': (_) => const SplashScreen(),
//           '/login': (_) => const LoginScreen(),
//           '/home': (_) => const HomeScreen(),
//           '/searchResults': (_) => const SearchScreen(),
//           '/hotel': (context) {
//             final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
//             return HotelDetailScreen(hotelId: args['hotelId']);
//           },
//         },
//         initialRoute: '/',
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'config/locator.dart' as di;
import 'config/theme.dart';

// Blocs
import 'presentation/bloc/auth/auth_bloc.dart';
import 'presentation/bloc/auth/auth_event.dart';
import 'presentation/bloc/property/property_bloc.dart';

// Screens
import 'presentation/screens/splash/splash_screen.dart';
import 'presentation/screens/auth/login_screen.dart';
import 'presentation/screens/home/home_screen.dart';
import 'presentation/screens/search/search_screen.dart';
import 'presentation/screens/hotel_detail/hotel_detail_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await di.init();
  runApp(const MyTravalyApp());
}

class MyTravalyApp extends StatelessWidget {
  const MyTravalyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (_) => di.sl<AuthBloc>()..add(AppStarted()),
        ),
        BlocProvider<PropertyBloc>(
          create: (_) => di.sl<PropertyBloc>(),
        ),
      ],
      child: MaterialApp(
        title: 'MyTravaly',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        initialRoute: '/',
        onGenerateRoute: (settings) {
          print("🚀 Navigating to: ${settings.name}");
          print("📦 Route arguments: ${settings.arguments}");

          switch (settings.name) {
            case '/':
              return MaterialPageRoute(builder: (_) => const SplashScreen());
            case '/login':
              return MaterialPageRoute(builder: (_) => const LoginScreen());
            case '/home':
              final args = settings.arguments as Map<String, dynamic>?;
              final token = args?['visitorToken'] ?? '';
              print("🏠 Passing visitorToken to Home: $token");
              return MaterialPageRoute(
                builder: (_) => HomeScreen(visitorToken: token),
              );
            case '/searchResults':
              final args = settings.arguments as Map<String, dynamic>;
              print("🔍 Search token: ${args['visitorToken']}");
              return MaterialPageRoute(
                builder: (_) =>
                    SearchScreen(visitorToken: args['visitorToken']),
              );
            case '/hotel':
              final args = settings.arguments as Map<String, dynamic>;
              return MaterialPageRoute(
                builder: (_) => HotelDetailScreen(hotelId: args['hotelId']),
              );
            default:
              return MaterialPageRoute(
                builder: (_) => const Scaffold(
                  body: Center(child: Text('404 - Page Not Found')),
                ),
              );
          }
        },
      ),
    );
  }
}
