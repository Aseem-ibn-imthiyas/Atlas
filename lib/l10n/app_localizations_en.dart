// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Atlas';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get tamil => 'Tamil';

  @override
  String get online => 'Online';

  @override
  String get offline => 'Offline';

  @override
  String helloUser(String userName) {
    return 'Hello, $userName! 👋';
  }

  @override
  String get homeSubtitle => 'Ready for your next adventure?';

  @override
  String get upcomingTrip => 'UPCOMING TRIP';

  @override
  String get yourNextAdventure => 'YOUR NEXT ADVENTURE';

  @override
  String get yourNextDestination => 'Your next destination';

  @override
  String get readyToExplore => 'Ready to explore?';

  @override
  String get createTripStartPlanning => 'Create a trip and start planning';

  @override
  String get viewTrip => 'View Trip';

  @override
  String get explore => 'Explore';

  @override
  String get itinerary => 'Itinerary';

  @override
  String get myTrips => 'My Trips';

  @override
  String get exploreDestinations => 'Explore Destinations';

  @override
  String get seeAll => 'See All';

  @override
  String get noDestinationsAvailable => 'No destinations available yet.';

  @override
  String get destination => 'Destination';

  @override
  String get discoverBeautifulDestination =>
      'Discover this beautiful destination.';

  @override
  String get yourSavedPlaces => 'Your Saved Places';

  @override
  String get noSavedPlaces => 'No saved places yet';

  @override
  String get saveDestinationsHint => 'Save destinations to find them here.';

  @override
  String get totalTrips => 'Total Trips';

  @override
  String get upcoming => 'Upcoming';

  @override
  String get placesSaved => 'Places Saved';

  @override
  String get journalEntries => 'Entries';

  @override
  String get travelOverview => 'Your Travel Overview';

  @override
  String get journalEntryCount => 'Entries';

  @override
  String get journalTripCount => 'Trips';

  @override
  String get journalPhotoCount => 'Photos';

  @override
  String get travelMemories => 'Travel Memories';

  @override
  String get noTravelMemories => 'No travel memories yet';

  @override
  String get createJournalHint =>
      'Create a journal entry to capture your journey.';

  @override
  String get myTravelExperience => 'My Travel Experience';

  @override
  String get locationNotSpecified => 'Location not specified';

  @override
  String get memoryFromJourney => 'A memory from your journey.';

  @override
  String get dateNotSet => 'Date not set';

  @override
  String get upcomingAdventure => 'Upcoming adventure';

  @override
  String get removedFromSavedPlaces => 'Removed from saved places.';

  @override
  String get addedToSavedPlaces => 'Added to saved places.';

  @override
  String get unableToUpdateSavedPlaces => 'Unable to update saved places.';

  @override
  String get unableToRemoveSavedPlace => 'Unable to remove saved place.';

  @override
  String get categoryDestination => 'DESTINATION';

  @override
  String get notifications => 'Notifications';

  @override
  String get notificationsSubtitle => 'Stay updated on your travel activities';

  @override
  String newNotifications(String count) {
    return '$count New';
  }

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get earlier => 'Earlier';

  @override
  String get justNow => 'Just now';

  @override
  String minutesAgo(String count) {
    return '$count min ago';
  }

  @override
  String hoursAgo(String count) {
    return '$count hours ago';
  }

  @override
  String daysAgo(String count) {
    return '$count days ago';
  }

  @override
  String get markAllAsRead => 'Mark all as read';

  @override
  String get allCaughtUp => 'You’re All Caught Up!';

  @override
  String get noNotifications => 'You have no notifications at the moment.';

  @override
  String get couldNotLoadNotifications =>
      'Could not load notifications.\nPlease try again.';

  @override
  String get exploreSubtitle => 'Discover extraordinary destinations';

  @override
  String get searchDestinations => 'Search destinations';

  @override
  String get destinationFiltersComingSoon => 'Destination filters coming soon.';

  @override
  String get all => 'All';

  @override
  String get nature => 'Nature';

  @override
  String get beaches => 'Beaches';

  @override
  String get culture => 'Culture';

  @override
  String get heritage => 'Heritage';

  @override
  String get wildlife => 'Wildlife';

  @override
  String get featured => 'FEATURED';

  @override
  String get offlineReady => '✓ Offline Ready';

  @override
  String get featuredDestinationError => 'Could not load featured destination.';

  @override
  String get featuredDestinationDescription =>
      'Experience ethereal misty peaks, sweeping green tea plantations, and the world-famous scenic railway.';

  @override
  String get scenicRail => 'Scenic Rail';

  @override
  String get waterfalls => 'Waterfalls';

  @override
  String get exploreGuide => 'Explore Guide';

  @override
  String get popularDestinations => 'Popular Destinations';

  @override
  String get allDestinations => 'All Destinations';

  @override
  String get allDestinationsComingSoon => 'All destinations coming soon.';

  @override
  String get popularDestinationsError => 'Could not load popular destinations.';

  @override
  String get noPopularDestinations => 'No popular destinations available.';

  @override
  String get exploreInterests => 'Explore by Interest';

  @override
  String get adventure => 'Adventure';

  @override
  String get exploreNature => 'Explore nature';

  @override
  String get exploreBeaches => 'Explore beaches';

  @override
  String get exploreCulture => 'Explore culture';

  @override
  String get exploreAdventure => 'Explore adventure';

  @override
  String interestComingSoon(String interest) {
    return '$interest destinations coming soon.';
  }

  @override
  String get destinationsError => 'Could not load destinations.';

  @override
  String get noDestinations => 'No destinations available.';

  @override
  String get sortBy => 'Sort by:';

  @override
  String get popular => 'Popular';

  @override
  String get name => 'Name';

  @override
  String get rating => 'Rating';

  @override
  String destinationsCount(String count) {
    return '$count destinations';
  }

  @override
  String get myTripsSubtitle => 'Your journeys, all in one place';

  @override
  String get tripAll => 'All';

  @override
  String get tripUpcoming => 'Upcoming';

  @override
  String get tripOngoing => 'Ongoing';

  @override
  String get tripCompleted => 'Completed';

  @override
  String get deleteTripTitle => 'Delete Trip?';

  @override
  String deleteTripConfirmation(String tripName) {
    return 'Are you sure you want to delete $tripName?';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get tripDeletedSuccessfully => 'Trip deleted successfully.';

  @override
  String couldNotDeleteTrip(String error) {
    return 'Could not delete trip: $error';
  }

  @override
  String get couldNotLoadTrips => 'Could not load your trips.';

  @override
  String get tryAgain => 'Try Again';

  @override
  String noTripsFound(String filter) {
    return 'No $filter trips found.';
  }

  @override
  String get tripOptions => 'Trip options';

  @override
  String get viewDetails => 'View Details';

  @override
  String get editTrip => 'Edit Trip';

  @override
  String get deleteTrip => 'Delete Trip';

  @override
  String get untitledTrip => 'Untitled Trip';

  @override
  String get travel => 'Travel';

  @override
  String get day => 'Day';

  @override
  String get days => 'Days';

  @override
  String get journals => 'Journals';

  @override
  String get journalSubtitle => 'Recall Travel Memories';

  @override
  String get yourTravelMemories => 'YOUR TRAVEL MEMORIES';

  @override
  String get journalTrips => 'Trips';

  @override
  String get journalPhotos => 'Photos';

  @override
  String get searchMemories => 'Search memories';

  @override
  String get allEntries => 'All Entries';

  @override
  String get recent => 'Recent';

  @override
  String get byTrip => 'By Trip';

  @override
  String get allTrips => 'All Trips';

  @override
  String get filterMemories => 'Filter Memories';

  @override
  String get selectTrip => 'Select Trip';

  @override
  String get featuredMemory => 'FEATURED MEMORY';

  @override
  String get synced => 'Synced';

  @override
  String get savedLocally => 'Saved locally';

  @override
  String get viewMemory => 'View Memory';

  @override
  String get yourMemories => 'Your Memories';

  @override
  String get sort => 'Sort';

  @override
  String get newest => 'Newest';

  @override
  String get oldest => 'Oldest';

  @override
  String get first => 'first';

  @override
  String get newestFirst => 'Newest first';

  @override
  String get oldestFirst => 'Oldest first';

  @override
  String get readEntry => 'Read Entry';

  @override
  String get editEntry => 'Edit Entry';

  @override
  String get deleteEntry => 'Delete Entry';

  @override
  String get deleteMemoryTitle => 'Delete Memory?';

  @override
  String get deleteMemoryConfirmation =>
      'Are you sure you want to delete this journal entry?';

  @override
  String get journalEntryDeleted => 'Journal entry deleted successfully.';

  @override
  String get unableToDeleteJournal => 'Unable to delete journal entry.';

  @override
  String get unableToLoadJournals => 'Unable to load journal entries.';

  @override
  String get noMemoriesFound => 'No memories found';

  @override
  String get unknownTrip => 'Unknown Trip';

  @override
  String filterByTrip(String trip) {
    return 'By Trip: $trip';
  }

  @override
  String get settingsSubtitle => 'Manage & Modify Account';

  @override
  String get accountSection => 'ACCOUNT';

  @override
  String get preferencesSection => 'PREFERENCES';

  @override
  String get supportSection => 'SUPPORT';

  @override
  String get manageProfile => 'Manage Profile';

  @override
  String get personalInformation => 'Personal information';

  @override
  String get securityPrivacy => 'Security & Privacy';

  @override
  String get accountSecurity => 'Account security';

  @override
  String get savedPlaces => 'Saved Places';

  @override
  String get favouriteDestinations => 'Your favourite destinations';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get pushAlerts => 'Push & alerts';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get darkModeSubtitle => 'Applies to the five main screens';

  @override
  String get appLanguage => 'App language';

  @override
  String get termsPolicies => 'Terms & Policies';

  @override
  String get privacyTerms => 'Privacy & terms of service';

  @override
  String get aboutAtlas => 'About Atlas';

  @override
  String get missionReleaseNotes => 'Mission & release notes';

  @override
  String get logoutTitle => 'Log Out';

  @override
  String get logoutConfirmation =>
      'Are you sure you want to sign out of your Atlas account?';

  @override
  String get logoutSubtitle => 'Sign out of your Atlas account';

  @override
  String get notificationPermissionDenied =>
      'Notification permission was not granted.';

  @override
  String get unableToSignOut => 'Unable to sign out. Please try again.';

  @override
  String get atlasUser => 'Atlas User';
}
