import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:airo_argus/theme/app_theme.dart';
import 'package:airo_argus/providers/auth_provider.dart';
import 'package:airo_argus/screens/login_screen.dart';
import 'package:airo_argus/screens/super_admin_dashboard.dart';
import 'package:airo_argus/screens/client_dashboard.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ThemeNotifier()),
      ],
      child: Consumer<ThemeNotifier>(
        builder: (context, themeNotifier, child) {
          return MaterialApp(
            builder: (context, child) {
              // Access theme mode directly or via media query if system
              final isDark =
                  themeNotifier.themeMode == ThemeMode.dark ||
                  (themeNotifier.themeMode == ThemeMode.system &&
                      MediaQuery.platformBrightnessOf(context) ==
                          Brightness.dark);

              return Container(
                decoration: BoxDecoration(
                  gradient: isDark
                      ? AppTheme.darkGradient
                      : AppTheme.lightGradient,
                ),
                child: ResponsiveBreakpoints.builder(
                  child: child!,
                  breakpoints: [
                    const Breakpoint(start: 0, end: 450, name: MOBILE),
                    const Breakpoint(start: 451, end: 800, name: TABLET),
                    const Breakpoint(start: 801, end: 1920, name: DESKTOP),
                    const Breakpoint(
                      start: 1921,
                      end: double.infinity,
                      name: '4K',
                    ),
                  ],
                ),
              );
            },
            title: 'Airo Argus',
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeNotifier.themeMode,
            home: const AuthWrapper(),
          );
        },
      ),
    );
  }
}

class ThemeNotifier with ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        context.read<AuthProvider>().tryAutoLogin();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    if (authProvider.isLoading && !authProvider.isAuthenticated) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: Colors.white)),
      );
    }

    if (!authProvider.isAuthenticated) {
      return const LoginScreen();
    }

    // Checking for ROLE_SUPER or ROLE_SUPER_ADMIN to be safe,
    // though ROLE_SUPER_ADMIN is the standard we set earlier.
    if (authProvider.userRole == 'ROLE_SUPER' ||
        authProvider.userRole == 'ROLE_SUPER_ADMIN') {
      return const SuperAdminDashboard();
    } else {
      return const ClientDashboard();
    }
  }
}
