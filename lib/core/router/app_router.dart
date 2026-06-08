import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/admin/presentation/admin_dashboard_screen.dart';
import '../../features/auth/application/auth_controller.dart';
import '../../features/auth/domain/entities/app_user.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/auth/presentation/welcome_screen.dart';
import '../../features/doctor/presentation/doctor_dashboard_screen.dart';
import '../../features/doctor/data/models/doctor_patient.dart';
import '../../features/doctor/presentation/doctor_patient_details_screen.dart';
import '../../features/lab_expert/presentation/lab_expert_dashboard_screen.dart';
import '../../features/patient/presentation/patient_dashboard_screen.dart';
import '../../features/splash/presentation/splash_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = AppRouterRefreshNotifier(ref);
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    initialLocation: AppRoute.splash.path,
    refreshListenable: refreshNotifier,
    routes: [
      GoRoute(
        path: AppRoute.splash.path,
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoute.welcome.path,
        builder: (_, __) => const WelcomeScreen(),
      ),
      GoRoute(
        path: AppRoute.login.path,
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoute.register.path,
        builder: (_, __) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoute.patient.path,
        builder: (_, __) => const PatientDashboardScreen(),
      ),
      GoRoute(
        path: AppRoute.doctor.path,
        builder: (_, __) => const DoctorDashboardScreen(),
      ),
      GoRoute(
        path: doctorPatientDetailsRoutePath,
        builder: (_, state) => DoctorPatientDetailsScreen(
          patientId: state.pathParameters['patientId']!,
          initialPatient: state.extra is DoctorPatientRouteExtra
              ? (state.extra! as DoctorPatientRouteExtra).patient
              : null,
        ),
      ),
      GoRoute(
        path: AppRoute.labExpert.path,
        builder: (_, __) => const LabExpertDashboardScreen(),
      ),
      GoRoute(
        path: AppRoute.admin.path,
        builder: (_, __) => const AdminDashboardScreen(),
      ),
    ],
    redirect: (_, state) {
      final authState = refreshNotifier.authState;
      final location = state.matchedLocation;
      final publicPaths = {
        AppRoute.splash.path,
        AppRoute.welcome.path,
        AppRoute.login.path,
        AppRoute.register.path,
      };

      if (location == AppRoute.splash.path) {
        return null;
      }

      final user = authState.user;
      if (user == null) {
        return publicPaths.contains(location) ? null : AppRoute.welcome.path;
      }

      final homePath = homePathForRole(user.role);
      if (publicPaths.contains(location)) {
        return homePath;
      }

      return _isWithinRoleScope(location, homePath) ? null : homePath;
    },
  );
});

class AppRouterRefreshNotifier extends ChangeNotifier {
  AppRouterRefreshNotifier(this._ref) {
    authState = _ref.read(authControllerProvider);
    _subscription = _ref.listen<AuthState>(
      authControllerProvider,
      (_, next) {
        authState = next;
        notifyListeners();
      },
    );
  }

  final Ref _ref;
  ProviderSubscription<AuthState>? _subscription;
  late AuthState authState;

  @override
  void dispose() {
    _subscription?.close();
    super.dispose();
  }
}

String homePathForRole(UserRole role) {
  switch (role) {
    case UserRole.patient:
      return AppRoute.patient.path;
    case UserRole.doctor:
      return AppRoute.doctor.path;
    case UserRole.labExpert:
      return AppRoute.labExpert.path;
    case UserRole.admin:
      return AppRoute.admin.path;
  }
}

bool _isWithinRoleScope(String location, String homePath) {
  return location == homePath || location.startsWith('$homePath/');
}

String doctorPatientDetailsLocation(String patientId) {
  return '${AppRoute.doctor.path}/patient/$patientId';
}

const doctorPatientDetailsRoutePath = '/doctor/patient/:patientId';

class DoctorPatientRouteExtra {
  const DoctorPatientRouteExtra({
    required this.patient,
  });

  final DoctorPatient patient;
}

enum AppRoute {
  splash('/splash'),
  welcome('/welcome'),
  login('/login'),
  register('/register'),
  patient('/patient'),
  doctor('/doctor'),
  labExpert('/lab-expert'),
  admin('/admin');

  const AppRoute(this.path);
  final String path;
}
