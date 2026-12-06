
import 'package:go_router/go_router.dart';

import 'package:atlas/features/authentication/presentation/screens/onboarding_screen.dart';
import 'package:atlas/features/authentication/presentation/screens/sign_in_screen.dart';
import 'package:atlas/features/authentication/presentation/screens/sign_up_screen.dart';
import 'package:atlas/features/authentication/presentation/screens/forgot_password_screen.dart';
import 'package:atlas/features/authentication/presentation/screens/check_mail_screen.dart';
import 'package:atlas/features/home/presentation/screens/home_screen.dart';
import 'package:atlas/features/explore/presentation/screens/explore_screen.dart';
import 'package:atlas/features/destination_details/screens/destination_details_screen.dart';
import 'package:atlas/features/trips/presentation/screens/my_trips_screen.dart';
import 'package:atlas/features/create_trip/presentation/screens/create_trip_screen.dart';
import 'package:atlas/features/edit_trip/presentation/screens/edit_trip_screen.dart';
import 'package:atlas/features/trip_details/presentation/screens/trip_details_screen.dart';
import 'package:atlas/features/trip_itinerary/presentation/screens/trip_itinerary_screen.dart';
import 'package:atlas/features/add_activity/presentation/screens/add_activity_screen.dart';
import 'package:atlas/features/edit_activity/presentation/screens/edit_activity_screen.dart';
import 'package:atlas/features/view_activity/presentation/screens/view_activity_screen.dart';
import 'package:atlas/features/journal/presentation/screens/journal_screen.dart';
import 'package:atlas/features/create_journal_entry/presentation/screens/create_journal_entry_screen.dart';
import 'package:atlas/features/edit_journal_entry/presentation/screens/edit_journal_entry_screen.dart';
import 'package:atlas/features/view_journal_entry/presentation/screens/view_journal_entry_screen.dart';
import 'package:atlas/features/saved_places/presentation/screens/saved_places_screen.dart';
import 'package:atlas/features/settings/presentation/screens/settings_screen.dart';
import 'package:atlas/shared/widgets/animated_navigation_bar.dart';
import 'package:atlas/features/settings/presentation/screens/edit_profile_screen.dart';
import 'package:atlas/features/settings/presentation/screens/security_privacy_screen.dart';
import 'package:atlas/features/settings/presentation/screens/language_screen.dart';
import 'package:atlas/features/settings/presentation/screens/terms_screen.dart';
import 'package:atlas/features/settings/presentation/screens/about_atlas_screen.dart';
import 'package:atlas/features/notifications/presentation/screens/notification_screen.dart';


class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/home',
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
        path: '/destination-details',
        builder: (context, state) => const DestinationDetailsScreen(),
      ),
      GoRoute(
        path: '/trips',
        builder: (context, state) => const MyTripsScreen(),
      ),
      GoRoute(
        path: '/create-trip',
        builder: (context, state) => const CreateTripScreen(),
      ),
      GoRoute(
        path: '/edit-trip',
        builder: (context, state) => const EditTripScreen(),
      ),
      GoRoute(
        path: '/trip-details',
        builder: (context, state) => const TripDetailsScreen(),
      ),
      GoRoute(
        path: '/trip-itinerary',
        builder: (context, state) => const TripItineraryScreen(),
      ),
      GoRoute(
        path: '/add-activity',
        builder: (context, state) => const AddActivityScreen(),
      ),
      GoRoute(
        path: '/edit-activity',
        builder: (context, state) => const EditActivityScreen(),
      ),
      GoRoute(
        path: '/view-activity',
        builder: (context, state) => const ViewActivityScreen(),
      ),
      GoRoute(
        path: '/journal',
        builder: (context, state) => const JournalScreen(),
      ),
      GoRoute(
        path: '/create-journal-entry',
        builder: (context, state) => const CreateJournalEntryScreen(),
      ),
      GoRoute(
        path: '/edit-journal-entry',
        builder: (context, state) => const EditJournalEntryScreen(),
      ),
      GoRoute(
        path: '/journal-entry-details',
        builder: (context, state) => const ViewJournalEntryScreen(),
      ),
      GoRoute(
        path: '/saved-places',
        builder: (context, state) => const SavedPlacesScreen(),
      ),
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
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationScreen(),
      ),
    ],
  );
}
