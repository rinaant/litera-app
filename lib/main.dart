import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme.dart';
import 'providers/providers.dart';
import 'screens/auth/auth_screen.dart';
import 'screens/home/home_screen.dart';

void main() => runApp(const LiteraApp());

class LiteraApp extends StatelessWidget {
  const LiteraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => TaskProvider()),
        ChangeNotifierProvider(create: (_) => ProjectProvider()),
      ],
      child: MaterialApp(
        title: 'Litera',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
        home: const _SplashRouter(),
      ),
    );
  }
}

class _SplashRouter extends StatefulWidget {
  const _SplashRouter();
  @override
  State<_SplashRouter> createState() => _SplashRouterState();
}

class _SplashRouterState extends State<_SplashRouter> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthProvider>().checkAuth();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (_, auth, __) {
        switch (auth.status) {
          case AuthStatus.initial:
          case AuthStatus.loading:
            return const _SplashScreen();
          case AuthStatus.authenticated:
            return const HomeScreen();
          default:
            return const AuthScreen();
        }
      },
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.c1,
    body: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 72, height: 72,
            decoration: BoxDecoration(color: AppColors.c2, borderRadius: BorderRadius.circular(20)),
            child: const Icon(Icons.layers_rounded, color: AppColors.c5, size: 36),
          ),
          const SizedBox(height: 20),
          const Text('Litera',
              style: TextStyle(color: AppColors.c5, fontSize: 28, fontWeight: FontWeight.w800,
                  letterSpacing: -0.5)),
          const SizedBox(height: 6),
          const Text('Kelola tugas & proyek Anda',
              style: TextStyle(color: AppColors.c4, fontSize: 13)),
          const SizedBox(height: 48),
          const CircularProgressIndicator(color: AppColors.c4, strokeWidth: 2),
        ],
      ),
    ),
  );
}
