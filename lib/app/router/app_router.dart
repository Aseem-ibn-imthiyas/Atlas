
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';

import 'package:atlas/features/authentication/presentation/screens/onboarding_screen.dart';
import 'package:atlas/features/authentication/presentation/screens/sign_in_screen.dart';
import 'package:atlas/features/authentication/presentation/screens/sign_up_screen.dart';
import 'package:atlas/features/authentication/presentation/screens/forgot_password_screen.dart';
import 'package:atlas/features/authentication/presentation/screens/check_mail_screen.dart';

import 'package:atlas/features/home/presentation/screens/home_screen.dart';

import 'package:atlas/features/explore/presentation/screens/explore_screen.dart';
import 'package:atlas/features/explore/presentation/screens/destination_details_screen.dart';

import 'package:atlas/features/trips/presentation/screens/my_trips_screen.dart';
import 'package:atlas/features/trips/presentation/screens/create_trip_screen.dart';
import 'package:atlas/features/trips/presentation/screens/edit_trip_screen.dart';
import 'package:atlas/features/trips/presentation/screens/trip_details_screen.dart';

import 'package:atlas/features/trip_itinerary/presentation/screens/trip_itinerary_screen.dart';
import 'package:atlas/features/trip_itinerary/presentation/screens/add_activity_screen.dart';
import 'package:atlas/features/trip_itinerary/presentation/screens/edit_activity_screen.dart';
import 'package:atlas/features/trip_itinerary/presentation/screens/view_activity_screen.dart';

import 'package:atlas/features/journal/presentation/screens/journal_screen.dart';
import 'package:atlas/features/journal/presentation/screens/create_journal_entry_screen.dart';
import 'package:atlas/features/journal/presentation/screens/edit_journal_entry_screen.dart';
import 'package:atlas/features/journal/presentation/screens/view_journal_entry_screen.dart';

import 'package:atlas/features/saved_places/presentation/screens/saved_places_screen.dart';

import 'package:atlas/features/settings/presentation/screens/settings_screen.dart';
import 'package:atlas/features/settings/presentation/screens/edit_profile_screen.dart';
import 'package:atlas/features/settings/presentation/screens/security_privacy_screen.dart';
import 'package:atlas/features/settings/presentation/screens/language_screen.dart';
import 'package:atlas/features/settings/presentation/screens/terms_screen.dart';
import 'package:atlas/features/settings/presentation/screens/about_atlas_screen.dart';

import 'package:atlas/features/notifications/presentation/screens/notification_screen.dart';

// Missing route argument screen.
Widget _missingArgumentScreen(String message) {
  return Scaffold(
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 16,
            color: Color(0xFF173B4A),
          ),
        ),
      ),
    ),
  );
}

// Refresh GoRouter whenever Firebase authentication state changes.
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<User?> stream) {
    _subscription = stream.listen((_) {
      notifyListeners();
    });
  }

  late final StreamSubscription<User?> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

class AppRouter {
  static final GoRouterRefreshStream _authRefresh =
  GoRouterRefreshStream(
    FirebaseAuth.instance.authStateChanges(),
  );

  static final GoRouter router = GoRouter(
    initialLocation: '/',
    refreshListenable: _authRefresh,

    // Firebase authentication-based route protection.
    redirect: (context, state) {
      final user = FirebaseAuth.instance.currentUser;
      final currentPath = state.uri.path;

      final isOnboarding = currentPath == '/';
      final isSignIn = currentPath == '/sign-in';
      final isSignUp = currentPath == '/sign-up';

      final isPasswordRecovery =
          currentPath == '/forgot-password' ||
              currentPath == '/check-mail';

      final isPublicRoute =
          isOnboarding ||
              isSignIn ||
              isSignUp ||
              isPasswordRecovery;

      if (user == null) {
        return isPublicRoute ? null : '/sign-in';
      }

      if (isOnboarding || isSignIn || isSignUp) {
        return '/home';
      }

      return null;
    },

    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/sign-in',
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: '/sign-up',
        builder: (context, state) => const SignUpScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/check-mail',
        builder: (context, state) => const CheckMailScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/explore',
        builder: (context, state) => const ExploreScreen(),
      ),
      GoRoute(
        path: '/destination-details/:destinationId',
        builder: (context, state) => DestinationDetailsScreen(
          destinationId: state.pathParameters['destinationId']!,
        ),
      ),
      GoRoute(
        path: '/trips',
        builder: (context, state) => const MyTripsScreen(),
      ),
      GoRoute(
        path: '/create-trip',
        builder: (context, state) => const CreateTripScreen(),
      ),

      // EDIT TRIP
      GoRoute(
        path: '/edit-trip',
        builder: (context, state) {
          final tripId = state.extra;

          if (tripId is! String || tripId.isEmpty) {
            return _missingArgumentScreen(
              'Trip ID is missing. Please select the trip again.',
            );
          }

          return EditTripScreen(tripId: tripId);
        },
      ),

      // TRIP DETAILS
      GoRoute(
        path: '/trip-details',
        builder: (context, state) {
          final tripId = state.extra;

          if (tripId is! String || tripId.isEmpty) {
            return _missingArgumentScreen(
              'Trip ID is missing. Please select a trip again.',
            );
          }

          return TripDetailsScreen(tripId: tripId);
        },
      ),

      // TRIP ITINERARY
      GoRoute(
        path: '/trip-itinerary',
        builder: (context, state) {
          final tripId = state.extra;

          if (tripId is! String || tripId.isEmpty) {
            return _missingArgumentScreen(
              'Trip ID is missing. Please open an itinerary from a trip.',
            );
          }

          return TripItineraryScreen(tripId: tripId);
        },
      ),

      // ADD ACTIVITY
      GoRoute(
        path: '/add-activity',
        builder: (context, state) {
          final data = state.extra;

          if (data is! Map<String, dynamic>) {
            return _missingArgumentScreen(
              'Activity information is missing. Please try again.',
            );
          }

          final tripId = data['tripId'];
          final day = data['day'];

          if (tripId is! String ||
              tripId.isEmpty ||
              day is! int) {
            return _missingArgumentScreen(
              'Invalid activity information. Please try again.',
            );
          }

          return AddActivityScreen(
            tripId: tripId,
            day: day,
          );
        },
      ),

      // VIEW ACTIVITY
      GoRoute(
        path: '/view-activity/:activityId',
        builder: (context, state) {
          final activityId = state.pathParameters['activityId'];

          if (activityId == null || activityId.isEmpty) {
            return _missingArgumentScreen(
              'Activity ID is missing. Please select the activity again.',
            );
          }

          return ViewActivityScreen(
            activityId: activityId,
          );
        },
      ),

      // EDIT ACTIVITY
      GoRoute(
        path: '/edit-activity/:activityId',
        builder: (context, state) {
          final activityId = state.pathParameters['activityId'];

          if (activityId == null || activityId.isEmpty) {
            return _missingArgumentScreen(
              'Activity ID is missing. Please select the activity again.',
            );
          }

          return EditActivityScreen(
            activityId: activityId,
          );
        },
      ),

      // JOURNAL
      GoRoute(
        path: '/journal',
        builder: (context, state) => const JournalScreen(),
      ),
      GoRoute(
        path: '/create-journal-entry',
        builder: (context, state) => const CreateJournalEntryScreen(),
      ),
      GoRoute(
        path: '/edit-journal-entry/:journalId',
        builder: (context, state) => EditJournalEntryScreen(
          journalId: state.pathParameters['journalId']!,
        ),
      ),
      GoRoute(
        path: '/journal-entry-details/:journalId',
        builder: (context, state) => ViewJournalEntryScreen(
          journalId: state.pathParameters['journalId']!,
        ),
      ),

      // SAVED PLACES
      GoRoute(
        path: '/saved-places',
        builder: (context, state) => const SavedPlacesScreen(),
      ),

      // SETTINGS
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: '/security-privacy',
        builder: (context, state) => const SecurityPrivacyScreen(),
      ),
      GoRoute(
        path: '/language',
        builder: (context, state) => const LanguageScreen(),
      ),
      GoRoute(
        path: '/terms',
        builder: (context, state) => const TermsScreen(),
      ),
      GoRoute(
        path: '/about',
        builder: (context, state) => const AboutAtlasScreen(),
      ),

      // NOTIFICATIONS
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationScreen(),
      ),
    ],
  );
}
