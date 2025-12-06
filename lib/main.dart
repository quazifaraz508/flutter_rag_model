import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'providers/chat_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/chat_screen.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    
    return MaterialApp(
      title: 'RAG Knowledge Base',
      debugShowCheckedModeBanner: false,
      themeMode: themeProvider.themeMode,
      theme: ThemeData(
        brightness: Brightness.light,
        primarySwatch: Colors.deepPurple,
        scaffoldBackgroundColor: Colors.grey[100],
        textTheme: GoogleFonts.interTextTheme(Theme.of(context).textTheme),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.deepPurple,
        scaffoldBackgroundColor: Colors.grey[900],
        textTheme: GoogleFonts.interTextTheme(Theme.of(context).textTheme).apply(
          bodyColor: Colors.grey[100],
          displayColor: Colors.grey[100],
        ),
        useMaterial3: true,
      ),
      home: const MainWrapper(),
    );
  }
}

class MainWrapper extends StatefulWidget {
  const MainWrapper({super.key});

  @override
  State<MainWrapper> createState() => _MainWrapperState();
}

class _MainWrapperState extends State<MainWrapper> {
  // Simple navigation state
  String _currentView = 'chat'; // 'chat', 'login', 'dashboard'

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    // If admin is logged in and was on login page, move to dashboard
    if (authProvider.isAdmin && _currentView == 'login') {
      _currentView = 'dashboard';
    }

    if (_currentView == 'chat') {
      return ChatScreen(
        onNavigateToAdmin: () {
          setState(() {
            _currentView = authProvider.isAdmin ? 'dashboard' : 'login';
          });
        },
      );
    } else if (_currentView == 'login') {
      return LoginScreen(
        onLoginSuccess: () {
          setState(() {
            _currentView = 'dashboard';
          });
        },
        onBack: () {
          setState(() {
            _currentView = 'chat';
          });
        },
      );
    } else {
      return DashboardScreen(
        onBack: () {
          setState(() {
            _currentView = 'chat';
          });
        },
        onLogout: () {
          authProvider.logout();
          setState(() {
            _currentView = 'chat';
          });
        },
      );
    }
  }
}
