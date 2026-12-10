import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ta.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ta'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Atlas'**
  String get appTitle;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @tamil.
  ///
  /// In en, this message translates to:
  /// **'Tamil'**
  String get tamil;

  /// No description provided for @online.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get online;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// No description provided for @helloUser.
  ///
  /// In en, this message translates to:
  /// **'Hello, {userName}! 👋'**
  String helloUser(String userName);

  /// No description provided for @homeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ready for your next adventure?'**
  String get homeSubtitle;

  /// No description provided for @upcomingTrip.
  ///
  /// In en, this message translates to:
  /// **'UPCOMING TRIP'**
  String get upcomingTrip;

  /// No description provided for @yourNextAdventure.
  ///
  /// In en, this message translates to:
  /// **'YOUR NEXT ADVENTURE'**
  String get yourNextAdventure;

  /// No description provided for @yourNextDestination.
  ///
  /// In en, this message translates to:
  /// **'Your next destination'**
  String get yourNextDestination;

  /// No description provided for @readyToExplore.
  ///
  /// In en, this message translates to:
  /// **'Ready to explore?'**
  String get readyToExplore;

  /// No description provided for @createTripStartPlanning.
  ///
  /// In en, this message translates to:
  /// **'Create a trip and start planning'**
  String get createTripStartPlanning;

  /// No description provided for @viewTrip.
  ///
  /// In en, this message translates to:
  /// **'View Trip'**
  String get viewTrip;

  /// No description provided for @explore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get explore;

  /// No description provided for @itinerary.
  ///
  /// In en, this message translates to:
  /// **'Itinerary'**
  String get itinerary;

  /// No description provided for @myTrips.
  ///
  /// In en, this message translates to:
  /// **'My Trips'**
  String get myTrips;

  /// No description provided for @exploreDestinations.
  ///
  /// In en, this message translates to:
  /// **'Explore Destinations'**
  String get exploreDestinations;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See All'**
  String get seeAll;

  /// No description provided for @noDestinationsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No destinations available yet.'**
  String get noDestinationsAvailable;

  /// No description provided for @destination.
  ///
  /// In en, this message translates to:
  /// **'Destination'**
  String get destination;

  /// No description provided for @discoverBeautifulDestination.
  ///
  /// In en, this message translates to:
  /// **'Discover this beautiful destination.'**
  String get discoverBeautifulDestination;

  /// No description provided for @yourSavedPlaces.
  ///
  /// In en, this message translates to:
  /// **'Your Saved Places'**
  String get yourSavedPlaces;

  /// No description provided for @noSavedPlaces.
  ///
  /// In en, this message translates to:
  /// **'No saved places yet'**
  String get noSavedPlaces;

  /// No description provided for @saveDestinationsHint.
  ///
  /// In en, this message translates to:
  /// **'Save destinations to find them here.'**
  String get saveDestinationsHint;

  /// No description provided for @totalTrips.
  ///
  /// In en, this message translates to:
  /// **'Total Trips'**
  String get totalTrips;

  /// No description provided for @upcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get upcoming;

  /// No description provided for @placesSaved.
  ///
  /// In en, this message translates to:
  /// **'Places Saved'**
  String get placesSaved;

  /// No description provided for @journalEntries.
  ///
  /// In en, this message translates to:
  /// **'Entries'**
  String get journalEntries;

  /// No description provided for @travelOverview.
  ///
  /// In en, this message translates to:
  /// **'Your Travel Overview'**
  String get travelOverview;

  /// No description provided for @journalEntryCount.
  ///
  /// In en, this message translates to:
  /// **'Entries'**
  String get journalEntryCount;

  /// No description provided for @journalTripCount.
  ///
  /// In en, this message translates to:
  /// **'Trips'**
  String get journalTripCount;

  /// No description provided for @journalPhotoCount.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get journalPhotoCount;

  /// No description provided for @travelMemories.
  ///
  /// In en, this message translates to:
  /// **'Travel Memories'**
  String get travelMemories;

  /// No description provided for @noTravelMemories.
  ///
  /// In en, this message translates to:
  /// **'No travel memories yet'**
  String get noTravelMemories;

  /// No description provided for @createJournalHint.
  ///
  /// In en, this message translates to:
  /// **'Create a journal entry to capture your journey.'**
  String get createJournalHint;

  /// No description provided for @myTravelExperience.
  ///
  /// In en, this message translates to:
  /// **'My Travel Experience'**
  String get myTravelExperience;

  /// No description provided for @locationNotSpecified.
  ///
  /// In en, this message translates to:
  /// **'Location not specified'**
  String get locationNotSpecified;

  /// No description provided for @memoryFromJourney.
  ///
  /// In en, this message translates to:
  /// **'A memory from your journey.'**
  String get memoryFromJourney;

  /// No description provided for @dateNotSet.
  ///
  /// In en, this message translates to:
  /// **'Date not set'**
  String get dateNotSet;

  /// No description provided for @upcomingAdventure.
  ///
  /// In en, this message translates to:
  /// **'Upcoming adventure'**
  String get upcomingAdventure;

  /// No description provided for @removedFromSavedPlaces.
  ///
  /// In en, this message translates to:
  /// **'Removed from saved places.'**
  String get removedFromSavedPlaces;

  /// No description provided for @addedToSavedPlaces.
  ///
  /// In en, this message translates to:
  /// **'Added to saved places.'**
  String get addedToSavedPlaces;

  /// No description provided for @unableToUpdateSavedPlaces.
  ///
  /// In en, this message translates to:
  /// **'Unable to update saved places.'**
  String get unableToUpdateSavedPlaces;

  /// No description provided for @unableToRemoveSavedPlace.
  ///
  /// In en, this message translates to:
  /// **'Unable to remove saved place.'**
  String get unableToRemoveSavedPlace;

  /// No description provided for @categoryDestination.
  ///
  /// In en, this message translates to:
  /// **'DESTINATION'**
  String get categoryDestination;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @notificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Stay updated on your travel activities'**
  String get notificationsSubtitle;

  /// No description provided for @newNotifications.
  ///
  /// In en, this message translates to:
  /// **'{count} New'**
  String newNotifications(String count);

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @earlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get earlier;

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get justNow;

  /// No description provided for @minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} min ago'**
  String minutesAgo(String count);

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} hours ago'**
  String hoursAgo(String count);

  /// No description provided for @daysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} days ago'**
  String daysAgo(String count);

  /// No description provided for @markAllAsRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get markAllAsRead;

  /// No description provided for @allCaughtUp.
  ///
  /// In en, this message translates to:
  /// **'You’re All Caught Up!'**
  String get allCaughtUp;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'You have no notifications at the moment.'**
  String get noNotifications;

  /// No description provided for @couldNotLoadNotifications.
  ///
  /// In en, this message translates to:
  /// **'Could not load notifications.\nPlease try again.'**
  String get couldNotLoadNotifications;

  /// No description provided for @exploreSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Discover extraordinary destinations'**
  String get exploreSubtitle;

  /// No description provided for @searchDestinations.
  ///
  /// In en, this message translates to:
  /// **'Search destinations'**
  String get searchDestinations;

  /// No description provided for @destinationFiltersComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Destination filters coming soon.'**
  String get destinationFiltersComingSoon;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @nature.
  ///
  /// In en, this message translates to:
  /// **'Nature'**
  String get nature;

  /// No description provided for @beaches.
  ///
  /// In en, this message translates to:
  /// **'Beaches'**
  String get beaches;

  /// No description provided for @culture.
  ///
  /// In en, this message translates to:
  /// **'Culture'**
  String get culture;

  /// No description provided for @heritage.
  ///
  /// In en, this message translates to:
  /// **'Heritage'**
  String get heritage;

  /// No description provided for @wildlife.
  ///
  /// In en, this message translates to:
  /// **'Wildlife'**
  String get wildlife;

  /// No description provided for @featured.
  ///
  /// In en, this message translates to:
  /// **'FEATURED'**
  String get featured;

  /// No description provided for @offlineReady.
  ///
  /// In en, this message translates to:
  /// **'✓ Offline Ready'**
  String get offlineReady;

  /// No description provided for @featuredDestinationError.
  ///
  /// In en, this message translates to:
  /// **'Could not load featured destination.'**
  String get featuredDestinationError;

  /// No description provided for @featuredDestinationDescription.
  ///
  /// In en, this message translates to:
  /// **'Experience ethereal misty peaks, sweeping green tea plantations, and the world-famous scenic railway.'**
  String get featuredDestinationDescription;

  /// No description provided for @scenicRail.
  ///
  /// In en, this message translates to:
  /// **'Scenic Rail'**
  String get scenicRail;

  /// No description provided for @waterfalls.
  ///
  /// In en, this message translates to:
  /// **'Waterfalls'**
  String get waterfalls;

  /// No description provided for @exploreGuide.
  ///
  /// In en, this message translates to:
  /// **'Explore Guide'**
  String get exploreGuide;

  /// No description provided for @popularDestinations.
  ///
  /// In en, this message translates to:
  /// **'Popular Destinations'**
  String get popularDestinations;

  /// No description provided for @allDestinations.
  ///
  /// In en, this message translates to:
  /// **'All Destinations'**
  String get allDestinations;

  /// No description provided for @allDestinationsComingSoon.
  ///
  /// In en, this message translates to:
  /// **'All destinations coming soon.'**
  String get allDestinationsComingSoon;

  /// No description provided for @popularDestinationsError.
  ///
  /// In en, this message translates to:
  /// **'Could not load popular destinations.'**
  String get popularDestinationsError;

  /// No description provided for @noPopularDestinations.
  ///
  /// In en, this message translates to:
  /// **'No popular destinations available.'**
  String get noPopularDestinations;

  /// No description provided for @exploreInterests.
  ///
  /// In en, this message translates to:
  /// **'Explore by Interest'**
  String get exploreInterests;

  /// No description provided for @adventure.
  ///
  /// In en, this message translates to:
  /// **'Adventure'**
  String get adventure;

  /// No description provided for @exploreNature.
  ///
  /// In en, this message translates to:
  /// **'Explore nature'**
  String get exploreNature;

  /// No description provided for @exploreBeaches.
  ///
  /// In en, this message translates to:
  /// **'Explore beaches'**
  String get exploreBeaches;

  /// No description provided for @exploreCulture.
  ///
  /// In en, this message translates to:
  /// **'Explore culture'**
  String get exploreCulture;

  /// No description provided for @exploreAdventure.
  ///
  /// In en, this message translates to:
  /// **'Explore adventure'**
  String get exploreAdventure;

  /// No description provided for @interestComingSoon.
  ///
  /// In en, this message translates to:
  /// **'{interest} destinations coming soon.'**
  String interestComingSoon(String interest);

  /// No description provided for @destinationsError.
  ///
  /// In en, this message translates to:
  /// **'Could not load destinations.'**
  String get destinationsError;

  /// No description provided for @noDestinations.
  ///
  /// In en, this message translates to:
  /// **'No destinations available.'**
  String get noDestinations;

  /// No description provided for @sortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by:'**
  String get sortBy;

  /// No description provided for @popular.
  ///
  /// In en, this message translates to:
  /// **'Popular'**
  String get popular;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @rating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get rating;

  /// No description provided for @destinationsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} destinations'**
  String destinationsCount(String count);

  /// No description provided for @myTripsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your journeys, all in one place'**
  String get myTripsSubtitle;

  /// No description provided for @tripAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get tripAll;

  /// No description provided for @tripUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get tripUpcoming;

  /// No description provided for @tripOngoing.
  ///
  /// In en, this message translates to:
  /// **'Ongoing'**
  String get tripOngoing;

  /// No description provided for @tripCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get tripCompleted;

  /// No description provided for @deleteTripTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Trip?'**
  String get deleteTripTitle;

  /// No description provided for @deleteTripConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete {tripName}?'**
  String deleteTripConfirmation(String tripName);

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @tripDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Trip deleted successfully.'**
  String get tripDeletedSuccessfully;

  /// No description provided for @couldNotDeleteTrip.
  ///
  /// In en, this message translates to:
  /// **'Could not delete trip: {error}'**
  String couldNotDeleteTrip(String error);

  /// No description provided for @couldNotLoadTrips.
  ///
  /// In en, this message translates to:
  /// **'Could not load your trips.'**
  String get couldNotLoadTrips;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// No description provided for @noTripsFound.
  ///
  /// In en, this message translates to:
  /// **'No {filter} trips found.'**
  String noTripsFound(String filter);

  /// No description provided for @tripOptions.
  ///
  /// In en, this message translates to:
  /// **'Trip options'**
  String get tripOptions;

  /// No description provided for @viewDetails.
  ///
  /// In en, this message translates to:
  /// **'View Details'**
  String get viewDetails;

  /// No description provided for @editTrip.
  ///
  /// In en, this message translates to:
  /// **'Edit Trip'**
  String get editTrip;

  /// No description provided for @deleteTrip.
  ///
  /// In en, this message translates to:
  /// **'Delete Trip'**
  String get deleteTrip;

  /// No description provided for @untitledTrip.
  ///
  /// In en, this message translates to:
  /// **'Untitled Trip'**
  String get untitledTrip;

  /// No description provided for @travel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get travel;

  /// No description provided for @day.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get day;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get days;

  /// No description provided for @journals.
  ///
  /// In en, this message translates to:
  /// **'Journals'**
  String get journals;

  /// No description provided for @journalSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Recall Travel Memories'**
  String get journalSubtitle;

  /// No description provided for @yourTravelMemories.
  ///
  /// In en, this message translates to:
  /// **'YOUR TRAVEL MEMORIES'**
  String get yourTravelMemories;

  /// No description provided for @journalTrips.
  ///
  /// In en, this message translates to:
  /// **'Trips'**
  String get journalTrips;

  /// No description provided for @journalPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get journalPhotos;

  /// No description provided for @searchMemories.
  ///
  /// In en, this message translates to:
  /// **'Search memories'**
  String get searchMemories;

  /// No description provided for @allEntries.
  ///
  /// In en, this message translates to:
  /// **'All Entries'**
  String get allEntries;

  /// No description provided for @recent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get recent;

  /// No description provided for @byTrip.
  ///
  /// In en, this message translates to:
  /// **'By Trip'**
  String get byTrip;

  /// No description provided for @allTrips.
  ///
  /// In en, this message translates to:
  /// **'All Trips'**
  String get allTrips;

  /// No description provided for @filterMemories.
  ///
  /// In en, this message translates to:
  /// **'Filter Memories'**
  String get filterMemories;

  /// No description provided for @selectTrip.
  ///
  /// In en, this message translates to:
  /// **'Select Trip'**
  String get selectTrip;

  /// No description provided for @featuredMemory.
  ///
  /// In en, this message translates to:
  /// **'FEATURED MEMORY'**
  String get featuredMemory;

  /// No description provided for @synced.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get synced;

  /// No description provided for @savedLocally.
  ///
  /// In en, this message translates to:
  /// **'Saved locally'**
  String get savedLocally;

  /// No description provided for @viewMemory.
  ///
  /// In en, this message translates to:
  /// **'View Memory'**
  String get viewMemory;

  /// No description provided for @yourMemories.
  ///
  /// In en, this message translates to:
  /// **'Your Memories'**
  String get yourMemories;

  /// No description provided for @sort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sort;

  /// No description provided for @newest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get newest;

  /// No description provided for @oldest.
  ///
  /// In en, this message translates to:
  /// **'Oldest'**
  String get oldest;

  /// No description provided for @first.
  ///
  /// In en, this message translates to:
  /// **'first'**
  String get first;

  /// No description provided for @newestFirst.
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get newestFirst;

  /// No description provided for @oldestFirst.
  ///
  /// In en, this message translates to:
  /// **'Oldest first'**
  String get oldestFirst;

  /// No description provided for @readEntry.
  ///
  /// In en, this message translates to:
  /// **'Read Entry'**
  String get readEntry;

  /// No description provided for @editEntry.
  ///
  /// In en, this message translates to:
  /// **'Edit Entry'**
  String get editEntry;

  /// No description provided for @deleteEntry.
  ///
  /// In en, this message translates to:
  /// **'Delete Entry'**
  String get deleteEntry;

  /// No description provided for @deleteMemoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Memory?'**
  String get deleteMemoryTitle;

  /// No description provided for @deleteMemoryConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this journal entry?'**
  String get deleteMemoryConfirmation;

  /// No description provided for @journalEntryDeleted.
  ///
  /// In en, this message translates to:
  /// **'Journal entry deleted successfully.'**
  String get journalEntryDeleted;

  /// No description provided for @unableToDeleteJournal.
  ///
  /// In en, this message translates to:
  /// **'Unable to delete journal entry.'**
  String get unableToDeleteJournal;

  /// No description provided for @unableToLoadJournals.
  ///
  /// In en, this message translates to:
  /// **'Unable to load journal entries.'**
  String get unableToLoadJournals;

  /// No description provided for @noMemoriesFound.
  ///
  /// In en, this message translates to:
  /// **'No memories found'**
  String get noMemoriesFound;

  /// No description provided for @unknownTrip.
  ///
  /// In en, this message translates to:
  /// **'Unknown Trip'**
  String get unknownTrip;

  /// No description provided for @filterByTrip.
  ///
  /// In en, this message translates to:
  /// **'By Trip: {trip}'**
  String filterByTrip(String trip);

  /// No description provided for @settingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage & Modify Account'**
  String get settingsSubtitle;

  /// No description provided for @accountSection.
  ///
  /// In en, this message translates to:
  /// **'ACCOUNT'**
  String get accountSection;

  /// No description provided for @preferencesSection.
  ///
  /// In en, this message translates to:
  /// **'PREFERENCES'**
  String get preferencesSection;

  /// No description provided for @supportSection.
  ///
  /// In en, this message translates to:
  /// **'SUPPORT'**
  String get supportSection;

  /// No description provided for @manageProfile.
  ///
  /// In en, this message translates to:
  /// **'Manage Profile'**
  String get manageProfile;

  /// No description provided for @personalInformation.
  ///
  /// In en, this message translates to:
  /// **'Personal information'**
  String get personalInformation;

  /// No description provided for @securityPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Security & Privacy'**
  String get securityPrivacy;

  /// No description provided for @accountSecurity.
  ///
  /// In en, this message translates to:
  /// **'Account security'**
  String get accountSecurity;

  /// No description provided for @savedPlaces.
  ///
  /// In en, this message translates to:
  /// **'Saved Places'**
  String get savedPlaces;

  /// No description provided for @favouriteDestinations.
  ///
  /// In en, this message translates to:
  /// **'Your favourite destinations'**
  String get favouriteDestinations;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @pushAlerts.
  ///
  /// In en, this message translates to:
  /// **'Push & alerts'**
  String get pushAlerts;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get darkMode;

  /// No description provided for @darkModeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Applies to the five main screens'**
  String get darkModeSubtitle;

  /// No description provided for @appLanguage.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get appLanguage;

  /// No description provided for @termsPolicies.
  ///
  /// In en, this message translates to:
  /// **'Terms & Policies'**
  String get termsPolicies;

  /// No description provided for @privacyTerms.
  ///
  /// In en, this message translates to:
  /// **'Privacy & terms of service'**
  String get privacyTerms;

  /// No description provided for @aboutAtlas.
  ///
  /// In en, this message translates to:
  /// **'About Atlas'**
  String get aboutAtlas;

  /// No description provided for @missionReleaseNotes.
  ///
  /// In en, this message translates to:
  /// **'Mission & release notes'**
  String get missionReleaseNotes;

  /// No description provided for @logoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get logoutTitle;

  /// No description provided for @logoutConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to sign out of your Atlas account?'**
  String get logoutConfirmation;

  /// No description provided for @logoutSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out of your Atlas account'**
  String get logoutSubtitle;

  /// No description provided for @notificationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Notification permission was not granted.'**
  String get notificationPermissionDenied;

  /// No description provided for @unableToSignOut.
  ///
  /// In en, this message translates to:
  /// **'Unable to sign out. Please try again.'**
  String get unableToSignOut;

  /// No description provided for @atlasUser.
  ///
  /// In en, this message translates to:
  /// **'Atlas User'**
  String get atlasUser;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ta'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ta':
      return AppLocalizationsTa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
