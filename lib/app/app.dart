import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/state/app_session.dart';
import '../features/auth/data/auth_repository.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/register_screen.dart';
import '../features/landing/presentation/landing_screen.dart';
import '../features/shell/presentation/main_shell.dart';
import 'theme/app_colors.dart';

enum _RootRoute { landing, login, register, main }

/// Top-level Celtic Trekking App configuration with persistent session bootstrap.
class CelticTrekkingApp extends StatefulWidget {
  const CelticTrekkingApp({super.key});

  @override
  State<CelticTrekkingApp> createState() => _CelticTrekkingAppState();
}

class _CelticTrekkingAppState extends State<CelticTrekkingApp> {
  _RootRoute _route = _RootRoute.landing;
  bool _restoring = true;

  @override
  void initState() {
    super.initState();
    _bootstrapSession();
  }

  Future<void> _bootstrapSession() async {
    final session = AppSession();
    await session.restoreFromStorage();
    if (!mounted) return;

    if (session.isLoggedIn) {
      final stillValid = await AuthRepository().refreshCurrentUser();
      if (!mounted) return;
      setState(() {
        _route = stillValid ? _RootRoute.main : _RootRoute.landing;
        _restoring = false;
      });
    } else {
      setState(() => _restoring = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lightIcons = _route == _RootRoute.landing && !_restoring;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness:
            lightIcons ? Brightness.light : Brightness.dark,
        statusBarBrightness: lightIcons ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: AppColors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: MaterialApp(
        title: 'Celtic Trekking',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: AppColors.background,
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.primaryBlue,
            primary: AppColors.primaryBlue,
            surface: AppColors.white,
          ),
        ),
        builder: (context, child) {
          return LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth > 500) {
                return Scaffold(
                  backgroundColor: const Color(0xFF071126),
                  body: Center(
                    child: Container(
                      width: (constraints.maxWidth - 32).clamp(320.0, 390.0),
                      height: (constraints.maxHeight - 32).clamp(500.0, 844.0),
                      margin: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(40),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.15),
                          width: 2,
                        ),
                      ),
                      padding: const EdgeInsets.all(6),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(34),
                        child: child ?? const SizedBox(),
                      ),
                    ),
                  ),
                );
              }
              return child ?? const SizedBox();
            },
          );
        },
        home: _buildHome(),
      ),
    );
  }

  Widget _buildHome() {
    if (_restoring) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: AppColors.primaryBlue,
          ),
        ),
      );
    }

    switch (_route) {
      case _RootRoute.landing:
        return LandingScreen(
          onExploreJourneys: () => setState(() => _route = _RootRoute.main),
          onSignIn: () => setState(() => _route = _RootRoute.login),
        );
      case _RootRoute.login:
        return LoginScreen(
          onBack: () => setState(() => _route = _RootRoute.landing),
          onOpenRegister: () => setState(() => _route = _RootRoute.register),
          onAuthenticated: () => setState(() => _route = _RootRoute.main),
          onContinueAsGuest: () => setState(() => _route = _RootRoute.main),
        );
      case _RootRoute.register:
        return RegisterScreen(
          onBack: () => setState(() => _route = _RootRoute.login),
          onRegistered: () => setState(() => _route = _RootRoute.main),
        );
      case _RootRoute.main:
        return MainShell(
          onOpenLogin: () => setState(() => _route = _RootRoute.login),
          onLoggedOut: () => setState(() => _route = _RootRoute.login),
        );
    }
  }
}
