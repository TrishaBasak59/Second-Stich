import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/widgets/main_shell_screen.dart';
import '../../features/authentication/presentation/auth_controller.dart';
import '../../features/authentication/presentation/forgot_password_screen.dart';
import '../../features/authentication/presentation/login_screen.dart';
import '../../features/authentication/presentation/register_screen.dart';
import '../../features/checkout/presentation/checkout_screen.dart';
import '../../features/explore/presentation/explore_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/orders/presentation/orders_screen.dart';
import '../../features/profile/presentation/edit_profile_screen.dart';
import '../../features/profile/presentation/payment_and_privacy_screens.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/profile/presentation/saved_addresses_screen.dart';
import '../../features/rental/presentation/rental_detail_screen.dart';
import '../../features/rental/presentation/rental_discovery_screen.dart';
import '../../features/repair/presentation/repair_booking_screen.dart';
import '../../features/repair/presentation/repair_service_detail_screen.dart';
import '../../features/repair/presentation/repair_services_screen.dart';
import '../../features/repair/presentation/repair_tracking_screen.dart';
import '../../features/splash/presentation/splash_screen.dart';
import '../../features/support/presentation/support_screen.dart';
import '../../features/wishlist/presentation/wishlist_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authControllerProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    redirect: (context, state) {
      final loc = state.matchedLocation;
      final isPublicRoute = loc == '/splash' ||
          loc == '/onboarding' ||
          loc == '/login' ||
          loc == '/register' ||
          loc == '/forgot-password';

      if (!authState.isInitialized && loc != '/splash') {
        return '/splash';
      }

      if (authState.isInitialized && !authState.isAuthenticated && !isPublicRoute) {
        return '/login';
      }

      if (authState.isAuthenticated &&
          (loc == '/login' || loc == '/register' || loc == '/onboarding')) {
        return '/home';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (_, _) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (_, _) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (_, _) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (_, _) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (_, _) => const ForgotPasswordScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShellScreen(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (_, _) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/explore',
                builder: (_, state) => ExploreScreen(
                  initialCategory: state.uri.queryParameters['category'],
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/orders',
                builder: (_, _) => const OrdersScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/saved',
                builder: (_, _) => const WishlistScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (_, _) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/repair/services',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, _) => const RepairServicesScreen(),
      ),
      GoRoute(
        path: '/repair/services/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, state) =>
            RepairServiceDetailScreen(serviceId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/repair/book',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, state) => RepairBookingScreen(
          preselectedServiceId: state.uri.queryParameters['serviceId'],
        ),
      ),
      GoRoute(
        path: '/repairs/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, state) =>
            RepairTrackingScreen(orderId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/rentals',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, _) => const RentalDiscoveryScreen(),
      ),
      GoRoute(
        path: '/rentals/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, state) =>
            RentalDetailScreen(productId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/checkout',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, state) => CheckoutScreen(
          payload: state.extra as CheckoutPayload,
        ),
      ),
      GoRoute(
        path: '/profile/edit',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, _) => const EditProfileScreen(),
      ),
      GoRoute(
        path: '/profile/addresses',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, _) => const SavedAddressesScreen(),
      ),
      GoRoute(
        path: '/profile/payments',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, _) => const PaymentMethodsScreen(),
      ),
      GoRoute(
        path: '/profile/privacy',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, _) => const PrivacySecurityScreen(),
      ),
      GoRoute(
        path: '/notifications',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, _) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/support',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, state) => SupportScreen(
          initialOrderRef: state.uri.queryParameters['orderRef'],
        ),
      ),
    ],
  );
});
