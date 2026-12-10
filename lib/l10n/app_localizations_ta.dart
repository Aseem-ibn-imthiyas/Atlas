// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tamil (`ta`).
class AppLocalizationsTa extends AppLocalizations {
  AppLocalizationsTa([String locale = 'ta']) : super(locale);

  @override
  String get appTitle => 'Atlas';

  @override
  String get settings => 'அமைப்புகள்';

  @override
  String get language => 'மொழி';

  @override
  String get english => 'ஆங்கிலம்';

  @override
  String get tamil => 'தமிழ்';

  @override
  String get online => 'இணையத்தில்';

  @override
  String get offline => 'இணைய இணைப்பு இல்லை';

  @override
  String helloUser(String userName) {
    return 'வணக்கம், $userName! 👋';
  }

  @override
  String get homeSubtitle => 'உங்கள் அடுத்த சாகசத்திற்கு தயாரா?';

  @override
  String get upcomingTrip => 'வரவிருக்கும் பயணம்';

  @override
  String get yourNextAdventure => 'உங்கள் அடுத்த சாகசம்';

  @override
  String get yourNextDestination => 'உங்கள் அடுத்த இலக்கு';

  @override
  String get readyToExplore => 'ஆராய தயாரா?';

  @override
  String get createTripStartPlanning =>
      'பயணத்தை உருவாக்கி திட்டமிடத் தொடங்குங்கள்';

  @override
  String get viewTrip => 'பயணத்தைப் பார்க்க';

  @override
  String get explore => 'ஆராயுங்கள்';

  @override
  String get itinerary => 'பயணத் திட்டம்';

  @override
  String get myTrips => 'எனது பயணங்கள்';

  @override
  String get exploreDestinations => 'இட ஆராய்வு';

  @override
  String get seeAll => 'அனைத்தும்';

  @override
  String get noDestinationsAvailable => 'தற்போது இடங்கள் எதுவும் இல்லை.';

  @override
  String get destination => 'இடம்';

  @override
  String get discoverBeautifulDestination =>
      'இந்த அழகான இடத்தைக் கண்டறியுங்கள்.';

  @override
  String get yourSavedPlaces => 'சேமித்த இடம்';

  @override
  String get noSavedPlaces => 'சேமிக்கப்பட்ட இடங்கள் எதுவும் இல்லை';

  @override
  String get saveDestinationsHint => 'இடங்களைச் சேமித்து இங்கே பார்க்கலாம்.';

  @override
  String get totalTrips => 'மொத்த பயணங்கள்';

  @override
  String get upcoming => 'வரவிருப்பவை';

  @override
  String get placesSaved => 'சேமித்த இடங்கள்';

  @override
  String get journalEntries => 'பதிவுகள்';

  @override
  String get travelOverview => 'உங்கள் பயண விவரங்கள்';

  @override
  String get journalEntryCount => 'பதிவுகள்';

  @override
  String get journalTripCount => 'பயணங்கள்';

  @override
  String get journalPhotoCount => 'புகைப்படங்கள்';

  @override
  String get travelMemories => 'பயண நினைவுகள்';

  @override
  String get noTravelMemories => 'பயண நினைவுகள் எதுவும் இல்லை';

  @override
  String get createJournalHint =>
      'உங்கள் பயணத்தைப் பதிவு செய்ய ஒரு குறிப்பை உருவாக்குங்கள்.';

  @override
  String get myTravelExperience => 'எனது பயண அனுபவம்';

  @override
  String get locationNotSpecified => 'இடம் குறிப்பிடப்படவில்லை';

  @override
  String get memoryFromJourney => 'உங்கள் பயணத்தின் ஒரு நினைவு.';

  @override
  String get dateNotSet => 'தேதி குறிப்பிடப்படவில்லை';

  @override
  String get upcomingAdventure => 'வரவிருக்கும் சாகசம்';

  @override
  String get removedFromSavedPlaces => 'சேமித்த இடங்களிலிருந்து நீக்கப்பட்டது.';

  @override
  String get addedToSavedPlaces => 'சேமித்த இடங்களில் சேர்க்கப்பட்டது.';

  @override
  String get unableToUpdateSavedPlaces =>
      'சேமித்த இடங்களைப் புதுப்பிக்க முடியவில்லை.';

  @override
  String get unableToRemoveSavedPlace => 'சேமித்த இடத்தை நீக்க முடியவில்லை.';

  @override
  String get categoryDestination => 'சுற்றுலா இடம்';

  @override
  String get notifications => 'அறிவிப்பு';

  @override
  String get notificationsSubtitle =>
      'உங்கள் பயணச் செயல்பாடுகள் பற்றிய புதுப்பிப்புகளைப் பெறுங்கள்';

  @override
  String newNotifications(String count) {
    return '$count புதியவை';
  }

  @override
  String get today => 'இன்று';

  @override
  String get yesterday => 'நேற்று';

  @override
  String get earlier => 'முந்தையவை';

  @override
  String get justNow => 'இப்போது';

  @override
  String minutesAgo(String count) {
    return '$count நிமிடங்களுக்கு முன்பு';
  }

  @override
  String hoursAgo(String count) {
    return '$count மணிநேரங்களுக்கு முன்பு';
  }

  @override
  String daysAgo(String count) {
    return '$count நாட்களுக்கு முன்பு';
  }

  @override
  String get markAllAsRead => 'அனைத்தையும் படித்ததாகக் குறிக்கவும்';

  @override
  String get allCaughtUp => 'அனைத்தும் புதுப்பிக்கப்பட்டுள்ளன!';

  @override
  String get noNotifications =>
      'தற்போது உங்களுக்கு அறிவிப்புகள் எதுவும் இல்லை.';

  @override
  String get couldNotLoadNotifications =>
      'அறிவிப்புகளை ஏற்ற முடியவில்லை.\nமீண்டும் முயற்சிக்கவும்.';

  @override
  String get exploreSubtitle => 'அற்புதமான சுற்றுலாத் தலங்களைக் கண்டறியுங்கள்';

  @override
  String get searchDestinations => 'தலங்களைத் தேடுங்கள்';

  @override
  String get destinationFiltersComingSoon =>
      'சுற்றுலாத் தல வடிகட்டிகள் விரைவில் கிடைக்கும்.';

  @override
  String get all => 'அனைத்தும்';

  @override
  String get nature => 'இயற்கை';

  @override
  String get beaches => 'கடற்கரைகள்';

  @override
  String get culture => 'கலாச்சாரம்';

  @override
  String get heritage => 'பாரம்பரியம்';

  @override
  String get wildlife => 'வனவிலங்குகள்';

  @override
  String get featured => 'சிறப்பம்சம்';

  @override
  String get offlineReady => '✓ இணையமின்றி...';

  @override
  String get featuredDestinationError =>
      'சிறப்புச் சுற்றுலாத் தலத்தை ஏற்ற முடியவில்லை.';

  @override
  String get featuredDestinationDescription =>
      'மூடுபனி சூழ்ந்த மலைச்சிகரங்கள், பரந்த தேயிலைத் தோட்டங்கள் மற்றும் உலகப் புகழ்பெற்ற அழகிய ரயில் பயணத்தை அனுபவியுங்கள்.';

  @override
  String get scenicRail => 'ரயில் பயணம்';

  @override
  String get waterfalls => 'நீர்வீழ்ச்சி';

  @override
  String get exploreGuide => 'வழிகாட்டி';

  @override
  String get popularDestinations => 'பிரபலமான தலங்கள்';

  @override
  String get allDestinations => 'அனைத்து தலங்கள்';

  @override
  String get allDestinationsComingSoon =>
      'அனைத்து சுற்றுலாத் தலங்களும் விரைவில் கிடைக்கும்.';

  @override
  String get popularDestinationsError =>
      'பிரபலமான சுற்றுலாத் தலங்களை ஏற்ற முடியவில்லை.';

  @override
  String get noPopularDestinations =>
      'பிரபலமான சுற்றுலாத் தலங்கள் எதுவும் இல்லை.';

  @override
  String get exploreInterests => 'விருப்பங்களின் அடிப்படையில் ஆராயுங்கள்';

  @override
  String get adventure => 'சாகசம்';

  @override
  String get exploreNature => 'இயற்கையை ஆராயுங்கள்';

  @override
  String get exploreBeaches => 'கடற்கரைகளை ஆராயுங்கள்';

  @override
  String get exploreCulture => 'கலாச்சாரத்தை ஆராயுங்கள்';

  @override
  String get exploreAdventure => 'சாகசங்களை ஆராயுங்கள்';

  @override
  String interestComingSoon(String interest) {
    return '$interest சுற்றுலாத் தலங்கள் விரைவில் கிடைக்கும்.';
  }

  @override
  String get destinationsError => 'சுற்றுலாத் தலங்களை ஏற்ற முடியவில்லை.';

  @override
  String get noDestinations => 'சுற்றுலாத் தலங்கள் எதுவும் இல்லை.';

  @override
  String get sortBy => 'வரிசை:';

  @override
  String get popular => 'பிரபலம்';

  @override
  String get name => 'பெயர்';

  @override
  String get rating => 'மதிப்பீடு';

  @override
  String destinationsCount(String count) {
    return '$count தலங்கள்';
  }

  @override
  String get myTripsSubtitle => 'உங்கள் பயணங்கள் அனைத்தும் ஒரே இடத்தில்';

  @override
  String get tripAll => 'அனைத்தும்';

  @override
  String get tripUpcoming => 'வரவிருக்கும்';

  @override
  String get tripOngoing => 'நடைபெறுகிறது';

  @override
  String get tripCompleted => 'நிறைவடைந்தது';

  @override
  String get deleteTripTitle => 'பயணத்தை நீக்கவா?';

  @override
  String deleteTripConfirmation(String tripName) {
    return '$tripName பயணத்தை நீக்க விரும்புகிறீர்களா?';
  }

  @override
  String get cancel => 'ரத்துசெய்';

  @override
  String get delete => 'நீக்கு';

  @override
  String get tripDeletedSuccessfully => 'பயணம் வெற்றிகரமாக நீக்கப்பட்டது.';

  @override
  String couldNotDeleteTrip(String error) {
    return 'பயணத்தை நீக்க முடியவில்லை: $error';
  }

  @override
  String get couldNotLoadTrips => 'உங்கள் பயணங்களை ஏற்ற முடியவில்லை.';

  @override
  String get tryAgain => 'மீண்டும் முயற்சிக்கவும்';

  @override
  String noTripsFound(String filter) {
    return '$filter பயணங்கள் எதுவும் இல்லை.';
  }

  @override
  String get tripOptions => 'பயண விருப்பங்கள்';

  @override
  String get viewDetails => 'விவரங்களைப் பார்க்க';

  @override
  String get editTrip => 'பயணத்தைத் திருத்து';

  @override
  String get deleteTrip => 'பயணத்தை நீக்கு';

  @override
  String get untitledTrip => 'பெயரிடப்படாத பயணம்';

  @override
  String get travel => 'பயணம்';

  @override
  String get day => 'நாள்';

  @override
  String get days => 'நாட்கள்';

  @override
  String get journals => 'குறிப்புகள்';

  @override
  String get journalSubtitle => 'பயண நினைவுகளை மீண்டும் நினைவுகூருங்கள்';

  @override
  String get yourTravelMemories => 'உங்கள் பயண நினைவுகள்';

  @override
  String get journalTrips => 'பயணங்கள்';

  @override
  String get journalPhotos => 'புகைப்படங்கள்';

  @override
  String get searchMemories => 'நினைவுகளைத் தேடுங்கள்';

  @override
  String get allEntries => 'பதிவுகள்';

  @override
  String get recent => 'சமீபம்';

  @override
  String get byTrip => 'பயணத்தின் அடிப்படையில்';

  @override
  String get allTrips => 'அனைத்து பயணங்கள்';

  @override
  String get filterMemories => 'நினைவுகளை வடிகட்டவும்';

  @override
  String get selectTrip => 'பயணத்தைத் தேர்ந்தெடுக்கவும்';

  @override
  String get featuredMemory => 'சிறப்பு நினைவு';

  @override
  String get synced => 'ஒத்திசை';

  @override
  String get savedLocally => 'சாதனத்தில் சேமிக்கப்பட்டது';

  @override
  String get viewMemory => 'நினைவு';

  @override
  String get yourMemories => 'உங்கள் நினைவுகள்';

  @override
  String get sort => 'வரிசை';

  @override
  String get newest => 'புதியவை';

  @override
  String get oldest => 'பழையவை';

  @override
  String get first => 'முதலில்';

  @override
  String get newestFirst => 'புதியவை';

  @override
  String get oldestFirst => 'பழையவை';

  @override
  String get readEntry => 'பதிவைப் படிக்கவும்';

  @override
  String get editEntry => 'பதிவைத் திருத்தவும்';

  @override
  String get deleteEntry => 'பதிவை நீக்கவும்';

  @override
  String get deleteMemoryTitle => 'நினைவை நீக்கவா?';

  @override
  String get deleteMemoryConfirmation =>
      'இந்தப் பயணக் குறிப்பை நீக்க விரும்புகிறீர்களா?';

  @override
  String get journalEntryDeleted => 'பயணக் குறிப்பு வெற்றிகரமாக நீக்கப்பட்டது.';

  @override
  String get unableToDeleteJournal => 'பயணக் குறிப்பை நீக்க முடியவில்லை.';

  @override
  String get unableToLoadJournals => 'பயணக் குறிப்புகளை ஏற்ற முடியவில்லை.';

  @override
  String get noMemoriesFound => 'நினைவுகள் எதுவும் இல்லை';

  @override
  String get unknownTrip => 'அறியப்படாத பயணம்';

  @override
  String filterByTrip(String trip) {
    return 'பயணம்: $trip';
  }

  @override
  String get settingsSubtitle => 'கணக்கை நிர்வகித்து மாற்றங்களைச் செய்யுங்கள்';

  @override
  String get accountSection => 'கணக்கு';

  @override
  String get preferencesSection => 'விருப்பத்தேர்வுகள்';

  @override
  String get supportSection => 'ஆதரவு';

  @override
  String get manageProfile => 'சுயவிவரத்தை நிர்வகிக்கவும்';

  @override
  String get personalInformation => 'தனிப்பட்ட தகவல்கள்';

  @override
  String get securityPrivacy => 'பாதுகாப்பு மற்றும் தனியுரிமை';

  @override
  String get accountSecurity => 'கணக்கு பாதுகாப்பு';

  @override
  String get savedPlaces => 'சேமித்த இடங்கள்';

  @override
  String get favouriteDestinations => 'உங்களுக்குப் பிடித்த இடங்கள்';

  @override
  String get notificationsTitle => 'அறிவிப்புகள்';

  @override
  String get pushAlerts => 'Push மற்றும் எச்சரிக்கைகள்';

  @override
  String get darkMode => 'இருண்ட பயன்முறை';

  @override
  String get darkModeSubtitle => 'முக்கிய ஐந்து திரைகளுக்கும் பொருந்தும்';

  @override
  String get appLanguage => 'செயலி மொழி';

  @override
  String get termsPolicies => 'விதிமுறை & கொள்கை';

  @override
  String get privacyTerms => 'தனியுரிமை மற்றும் சேவை விதிமுறைகள்';

  @override
  String get aboutAtlas => 'Atlas பற்றி';

  @override
  String get missionReleaseNotes => 'நோக்கம் மற்றும் வெளியீட்டுக் குறிப்புகள்';

  @override
  String get logoutTitle => 'வெளியேறு';

  @override
  String get logoutConfirmation =>
      'உங்கள் Atlas கணக்கிலிருந்து வெளியேற விரும்புகிறீர்களா?';

  @override
  String get logoutSubtitle => 'உங்கள் Atlas கணக்கிலிருந்து வெளியேறவும்';

  @override
  String get notificationPermissionDenied =>
      'அறிவிப்பு அனுமதி வழங்கப்படவில்லை.';

  @override
  String get unableToSignOut => 'வெளியேற முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get atlasUser => 'Atlas பயனர்';
}
