import 'package:flutter/material.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'routes/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'core/di/service_locator.dart';
import 'core/navigation/custom_page_routes.dart';
import 'blocs/patient/patient_bloc.dart';
import 'blocs/observation/observation_bloc.dart';
import 'blocs/auth/auth_bloc.dart';
import 'blocs/auth/auth_event.dart';
import 'blocs/auth/auth_state.dart';
import 'core/constants/app_colors.dart';
import 'screens/auth/sign_in_screen.dart';
import 'screens/main/main_screen.dart';
import 'services/auth_service.dart';
import 'utils/performance_utils.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize performance monitoring
  PerformanceUtils.startFrameMonitoring();
  MemoryMonitor.startMonitoring();

  // Initialize service locator with mock API
  await ServiceLocator().init(useMockApi: false);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (context) =>
              AuthBloc(authService: AuthService())
                ..add(const CheckAuthStatus()), // Check for existing session
        ),
        BlocProvider<PatientBloc>(
          create: (context) => ServiceLocator().patientBloc,
        ),
        BlocProvider<ObservationBloc>(
          create: (context) => ServiceLocator().observationBloc,
        ),
      ],
      child: MaterialApp(
        title: 'Healthcare App',
        debugShowCheckedModeBanner: false,
        initialRoute: '/',
        routes: {'/': (context) => const AuthWrapper(), ...AppRoutes.routes},
        // Add custom page transitions to theme
        theme: AppTheme.lightTheme.copyWith(
          pageTransitionsTheme: const PageTransitionsTheme(
            builders: {
              TargetPlatform.android: CustomPageTransitionBuilder(),
              TargetPlatform.iOS: CustomPageTransitionBuilder(),
            },
          ),
        ),
      ),
    );
  }
}

// AuthWrapper to handle initial routing based on auth state
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is AuthLoading) {
          return const Scaffold(
            backgroundColor: AppColors.background,
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (state is AuthAuthenticated) {
          // User is logged in, go to main app
          return const MainScreen();
        }

        // User is not logged in, go to sign in
        return const SignInScreen();
      },
    );
  }
}
