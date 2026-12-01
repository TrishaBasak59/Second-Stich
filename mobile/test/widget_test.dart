import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secondstitch/app/theme/app_colors.dart';
import 'package:secondstitch/app/theme/app_theme.dart';
import 'package:secondstitch/core/widgets/ss_bottom_nav.dart';
import 'package:secondstitch/core/widgets/ss_buttons.dart';
import 'package:secondstitch/core/widgets/ss_states.dart';
import 'package:secondstitch/features/authentication/presentation/login_screen.dart';
import 'package:secondstitch/features/onboarding/presentation/onboarding_screen.dart';
import 'package:secondstitch/shared/models/rental_models.dart';
import 'package:secondstitch/shared/models/repair_models.dart';
import 'package:secondstitch/shared/models/user_model.dart';

void main() {
  group('Domain models', () {
    test('UserModel parses JSON and computes initials', () {
      final user = UserModel.fromJson({
        'id': 'u1',
        'fullName': 'Ayesha Rahman',
        'email': 'ayesha@secondstitch.app',
        'phone': '+8801711000111',
      });
      expect(user.firstName, 'Ayesha');
      expect(user.initials, 'AR');
    });

    test('RepairOrderModel parses timeline and active state', () {
      final order = RepairOrderModel.fromJson({
        '_id': 'o1',
        'orderCode': 'SS-2048',
        'serviceTitleSnapshot': 'Alterations & fitting',
        'garmentCategory': 'Tops',
        'garmentTitle': 'Linen shirt',
        'issueDescription': 'Shorten sleeves',
        'pickupAddress': {'label': 'Home', 'street': 'House 12', 'area': 'Dhanmondi', 'city': 'Dhaka'},
        'pickupDate': '2026-12-05T00:00:00.000Z',
        'pickupTimeSlot': '10:00 AM - 1:00 PM',
        'estimatedPrice': 250,
        'pickupFee': 80,
        'totalPrice': 330,
        'status': 'In Progress',
        'timeline': [
          {'status': 'Pending', 'title': 'Request received', 'note': 'Confirmed', 'timestamp': '2026-12-01T10:00:00.000Z'},
        ],
      });
      expect(order.isActive, true);
      expect(order.isCompleted, false);
      expect(order.timeline.length, 1);
    });

    test('RentalProductModel and RentalAvailabilityResult parse correctly', () {
      final product = RentalProductModel.fromJson({
        '_id': 'r1',
        'title': 'Satin evening dress',
        'slug': 'satin-evening-dress',
        'category': 'Dresses',
        'occasion': 'Evening',
        'condition': 'MINT',
        'description': 'Fluid champagne satin dress.',
        'images': ['/uploads/catalog/rental_satin_dress.jpg'],
        'sizes': ['S', 'M', 'L'],
        'pricePerPeriod': 850,
        'periodDays': 3,
      });
      final avail = RentalAvailabilityResult.fromJson({
        'available': true,
        'durationDays': 3,
        'rentalSubtotal': 850,
        'deliveryFee': 80,
        'cleaningFee': 0,
        'securityDeposit': 800,
        'totalAmount': 930,
      });
      expect(product.sizes, ['S', 'M', 'L']);
      expect(avail.available, true);
      expect(avail.totalAmount, 930);
    });
  });

  group('Design system & screen widgets', () {
    testWidgets('SsPrimaryButton triggers callback and shows loading state', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: SsPrimaryButton(
              label: 'Book a repair',
              onPressed: () => tapped = true,
            ),
          ),
        ),
      );
      await tester.tap(find.text('Book a repair'));
      expect(tapped, true);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: SsPrimaryButton(
              label: 'Book a repair',
              isLoading: true,
              onPressed: null,
            ),
          ),
        ),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('SsBottomNavBar renders exact 5 SecondStitch items', (tester) async {
      int selected = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            bottomNavigationBar: SsBottomNavBar(
              currentIndex: 0,
              onTap: (i) => selected = i,
            ),
          ),
        ),
      );

      for (final label in ['Home', 'Explore', 'Orders', 'Saved', 'Profile']) {
        expect(find.text(label), findsOneWidget);
      }

      await tester.tap(find.text('Orders'));
      expect(selected, 2);
    });

    testWidgets('SsEmptyState displays title and action button', (tester) async {
      var clicked = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: SsEmptyState(
              icon: Icons.favorite_border_rounded,
              title: 'Empty saved list',
              subtitle: 'Save pieces to find them easily.',
              actionLabel: 'Browse collection',
              onAction: () => clicked = true,
            ),
          ),
        ),
      );
      expect(find.text('Empty saved list'), findsOneWidget);
      await tester.tap(find.text('Browse collection'));
      expect(clicked, true);
    });

    testWidgets('LoginScreen validates empty fields cleanly', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.light,
            home: const LoginScreen(),
          ),
        ),
      );

      expect(find.text('Welcome back.'), findsOneWidget);
      await tester.tap(find.text('Sign in'));
      await tester.pump();
      expect(find.text('Email is required'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);
    });

    testWidgets('OnboardingScreen advances slides on Continue tap', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.light,
            home: const OnboardingScreen(),
          ),
        ),
      );
      expect(find.text('01 / 03'), findsOneWidget);
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('02 / 03'), findsOneWidget);
    });

    test('Brand palette uses exact SecondStitch hex values', () {
      expect(AppColors.primaryBackground, const Color(0xFFF7F4EF));
      expect(AppColors.secondaryBackground, const Color(0xFFE8DFD3));
      expect(AppColors.primaryText, const Color(0xFF2B1915));
      expect(AppColors.secondaryText, const Color(0xFF8F8982));
      expect(AppColors.accent, const Color(0xFFB7AA9A));
      expect(AppColors.cardBackground, const Color(0xFFFFFFFF));
      expect(AppColors.border, const Color(0xFFE9E2D9));
      expect(AppColors.softBackground, const Color(0xFFF1ECE5));
    });
  });
}
