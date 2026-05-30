import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:connex/app/app_routes.dart';
import 'package:connex/view_models/splash/splash_screen_view_model.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late SplashViewModel _viewModel;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewModel = context.read<SplashViewModel>();
      _viewModel.addListener(_onViewModelChanged);
      _viewModel.start();
    });
  }

  void _onViewModelChanged() {
    final route = _viewModel.resolvedRoute;
    if (route == null) return;

    switch (route) {
      case SplashRoute.onboarding:
        Navigator.pushReplacementNamed(context, AppRoutes.onboarding);
        break;

      case SplashRoute.setupProfile:
        Navigator.pushReplacementNamed(context, AppRoutes.setupProfile);
        break;

      case SplashRoute.home:
        Navigator.pushReplacementNamed(context, AppRoutes.home);
        break;
    }
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onViewModelChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator(strokeWidth: 2)),
    );
  }
}
