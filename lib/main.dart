import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:mytravarly_app/presentation/bloc/search/search_bloc.dart';
import 'package:mytravarly_app/presentation/screens/home/home_screen.dart';
import 'package:mytravarly_app/presentation/screens/profile/profile_screen.dart';
import 'config/locator.dart' as di;
import 'config/theme.dart';

// Blocs
import 'core/constants/app_colors.dart' hide AppTheme;
import 'data/repositories/search_repository.dart';
import 'presentation/bloc/auth/auth_bloc.dart';
import 'presentation/bloc/auth/auth_event.dart';
import 'presentation/bloc/property/property_bloc.dart';

// Screens
import 'presentation/screens/splash/splash_screen.dart';
import 'presentation/screens/auth/login_screen.dart';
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
              return MaterialPageRoute(
                builder: (_) => MainNavigation(visitorToken: token), // ✅ FIXED
              );

            case '/searchResults':
              final args = settings.arguments as Map<String, dynamic>;
              return MaterialPageRoute(
                builder: (_) => SearchScreen(visitorToken: args['visitorToken']),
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


class MainNavigation extends StatefulWidget {
  final String visitorToken;
  const MainNavigation({super.key, required this.visitorToken});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(visitorToken: widget.visitorToken),
      BlocProvider(
        create: (_) => SearchBloc(SearchRepository()),
        child: SearchScreen(visitorToken: widget.visitorToken),
      ),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: screens[_currentIndex],

      bottomNavigationBar: Container(
        height: 65,
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              blurRadius: 15,
              color: Colors.black.withOpacity(0.09),
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (i) => setState(() => _currentIndex = i),
          backgroundColor: Colors.white,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: Colors.grey.shade500,
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          iconSize: 26,

          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: "Home"),
            BottomNavigationBarItem(icon: Icon(Icons.search_rounded), label: "Search"),
            BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: "Profile"),
          ],
        ),
      ),
    );
  }
}
