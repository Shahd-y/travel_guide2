import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Travel Guide'**
  String get appName;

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

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get arabic;

  /// No description provided for @languageChangedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Language changed successfully'**
  String get languageChangedSuccessfully;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from Gallery'**
  String get chooseFromGallery;

  /// No description provided for @takeAPhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a Photo'**
  String get takeAPhoto;

  /// No description provided for @tripPreferences.
  ///
  /// In en, this message translates to:
  /// **'Trip Preferences'**
  String get tripPreferences;

  /// No description provided for @currency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currency;

  /// No description provided for @distanceUnits.
  ///
  /// In en, this message translates to:
  /// **'Distance Units'**
  String get distanceUnits;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @pushNotifications.
  ///
  /// In en, this message translates to:
  /// **'Push Notifications'**
  String get pushNotifications;

  /// No description provided for @tripUpdates.
  ///
  /// In en, this message translates to:
  /// **'Trip Updates'**
  String get tripUpdates;

  /// No description provided for @promotions.
  ///
  /// In en, this message translates to:
  /// **'Promotions'**
  String get promotions;

  /// No description provided for @security.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get security;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePassword;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @termsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfService;

  /// No description provided for @support.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get support;

  /// No description provided for @helpCenter.
  ///
  /// In en, this message translates to:
  /// **'Help Center'**
  String get helpCenter;

  /// No description provided for @contactSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact Support'**
  String get contactSupport;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @logoutFailed.
  ///
  /// In en, this message translates to:
  /// **'Logout failed:'**
  String get logoutFailed;

  /// No description provided for @discover.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get discover;

  /// No description provided for @favorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favorites;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @mapWillAppearHere.
  ///
  /// In en, this message translates to:
  /// **'Map will appear here'**
  String get mapWillAppearHere;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @updateYourPersonalInformation.
  ///
  /// In en, this message translates to:
  /// **'Update your personal information'**
  String get updateYourPersonalInformation;

  /// No description provided for @myBookings.
  ///
  /// In en, this message translates to:
  /// **'My Bookings'**
  String get myBookings;

  /// No description provided for @hotelsRestaurantsAttractions.
  ///
  /// In en, this message translates to:
  /// **'Hotels, restaurants & attractions'**
  String get hotelsRestaurantsAttractions;

  /// No description provided for @tripHistory.
  ///
  /// In en, this message translates to:
  /// **'Trip History'**
  String get tripHistory;

  /// No description provided for @viewYourPastTrips.
  ///
  /// In en, this message translates to:
  /// **'View your past trips'**
  String get viewYourPastTrips;

  /// No description provided for @preferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get preferences;

  /// No description provided for @languageCurrencyNotifications.
  ///
  /// In en, this message translates to:
  /// **'Language, currency, notifications'**
  String get languageCurrencyNotifications;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @faqsAndSupport.
  ///
  /// In en, this message translates to:
  /// **'FAQs and support'**
  String get faqsAndSupport;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'App Version'**
  String get appVersion;

  /// No description provided for @guest.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get guest;

  /// No description provided for @memberSince.
  ///
  /// In en, this message translates to:
  /// **'Member since'**
  String get memberSince;

  /// No description provided for @trips.
  ///
  /// In en, this message translates to:
  /// **'Trips'**
  String get trips;

  /// No description provided for @bookings.
  ///
  /// In en, this message translates to:
  /// **'Bookings'**
  String get bookings;

  /// No description provided for @reviews.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get reviews;

  /// No description provided for @receiveAlertsAndUpdates.
  ///
  /// In en, this message translates to:
  /// **'Receive alerts and updates'**
  String get receiveAlertsAndUpdates;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get logOut;

  /// No description provided for @changeProfilePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change Profile Photo'**
  String get changeProfilePhoto;

  /// No description provided for @areYouSureLogout.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out of your account?'**
  String get areYouSureLogout;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back! nice to see you again'**
  String get welcomeBack;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @emailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email is required'**
  String get emailRequired;

  /// No description provided for @enterValidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get enterValidEmail;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required'**
  String get passwordRequired;

  /// No description provided for @passwordMinLength.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get passwordMinLength;

  /// No description provided for @notYetMember.
  ///
  /// In en, this message translates to:
  /// **'Not yet a member? '**
  String get notYetMember;

  /// No description provided for @signUpNow.
  ///
  /// In en, this message translates to:
  /// **'Sign up now'**
  String get signUpNow;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUp;

  /// No description provided for @createNewAccount.
  ///
  /// In en, this message translates to:
  /// **'Create a new account'**
  String get createNewAccount;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @managerFullName.
  ///
  /// In en, this message translates to:
  /// **'Manager Full Name'**
  String get managerFullName;

  /// No description provided for @fullNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Full Name is required'**
  String get fullNameRequired;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPassword;

  /// No description provided for @confirmPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password is required'**
  String get confirmPasswordRequired;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? '**
  String get alreadyHaveAccount;

  /// No description provided for @registeringAs.
  ///
  /// In en, this message translates to:
  /// **'I am registering as:'**
  String get registeringAs;

  /// No description provided for @traveler.
  ///
  /// In en, this message translates to:
  /// **'Traveler'**
  String get traveler;

  /// No description provided for @bookHotelsRestaurants.
  ///
  /// In en, this message translates to:
  /// **'Book hotels & restaurants'**
  String get bookHotelsRestaurants;

  /// No description provided for @business.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get business;

  /// No description provided for @manageMyProperty.
  ///
  /// In en, this message translates to:
  /// **'Manage my property'**
  String get manageMyProperty;

  /// No description provided for @businessType.
  ///
  /// In en, this message translates to:
  /// **'Business Type:'**
  String get businessType;

  /// No description provided for @hotel.
  ///
  /// In en, this message translates to:
  /// **'Hotel'**
  String get hotel;

  /// No description provided for @restaurant.
  ///
  /// In en, this message translates to:
  /// **'Restaurant'**
  String get restaurant;

  /// No description provided for @businessNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Business name is required'**
  String get businessNameRequired;

  /// No description provided for @completeBusinessProfileNote.
  ///
  /// In en, this message translates to:
  /// **'You can complete your business profile after sign up.'**
  String get completeBusinessProfileNote;

  /// No description provided for @atLeast6Characters.
  ///
  /// In en, this message translates to:
  /// **'At least 6 characters'**
  String get atLeast6Characters;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @noHotelsFound.
  ///
  /// In en, this message translates to:
  /// **'No hotels found.'**
  String get noHotelsFound;

  /// No description provided for @noRestaurantsFound.
  ///
  /// In en, this message translates to:
  /// **'No restaurants found.'**
  String get noRestaurantsFound;

  /// No description provided for @noAttractionsFound.
  ///
  /// In en, this message translates to:
  /// **'No attractions found.'**
  String get noAttractionsFound;

  /// No description provided for @noToursFound.
  ///
  /// In en, this message translates to:
  /// **'No tours found.'**
  String get noToursFound;

  /// No description provided for @hotels.
  ///
  /// In en, this message translates to:
  /// **'Hotels'**
  String get hotels;

  /// No description provided for @restaurants.
  ///
  /// In en, this message translates to:
  /// **'Restaurants'**
  String get restaurants;

  /// No description provided for @attractions.
  ///
  /// In en, this message translates to:
  /// **'Attractions'**
  String get attractions;

  /// No description provided for @tours.
  ///
  /// In en, this message translates to:
  /// **'Tours'**
  String get tours;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories;

  /// No description provided for @popularPlaces.
  ///
  /// In en, this message translates to:
  /// **'Popular Places'**
  String get popularPlaces;

  /// No description provided for @noPopularPlacesYet.
  ///
  /// In en, this message translates to:
  /// **'No popular places yet'**
  String get noPopularPlacesYet;

  /// No description provided for @aboutThisHotel.
  ///
  /// In en, this message translates to:
  /// **'About this Hotel'**
  String get aboutThisHotel;

  /// No description provided for @aboutThisRestaurant.
  ///
  /// In en, this message translates to:
  /// **'About this Restaurant'**
  String get aboutThisRestaurant;

  /// No description provided for @aboutThisAttraction.
  ///
  /// In en, this message translates to:
  /// **'About this Attraction'**
  String get aboutThisAttraction;

  /// No description provided for @aboutThisTour.
  ///
  /// In en, this message translates to:
  /// **'About this Tour'**
  String get aboutThisTour;

  /// No description provided for @noDescriptionAvailable.
  ///
  /// In en, this message translates to:
  /// **'No description available.'**
  String get noDescriptionAvailable;

  /// No description provided for @bookNow.
  ///
  /// In en, this message translates to:
  /// **'Book Now'**
  String get bookNow;

  /// No description provided for @reserveTable.
  ///
  /// In en, this message translates to:
  /// **'Reserve a Table'**
  String get reserveTable;

  /// No description provided for @guestReviews.
  ///
  /// In en, this message translates to:
  /// **'Guest Reviews'**
  String get guestReviews;

  /// No description provided for @noReviewsYet.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet. Be the first!'**
  String get noReviewsYet;

  /// No description provided for @writeReview.
  ///
  /// In en, this message translates to:
  /// **'Write a Review'**
  String get writeReview;

  /// No description provided for @shareExperience.
  ///
  /// In en, this message translates to:
  /// **'Share Your Experience'**
  String get shareExperience;

  /// No description provided for @yourName.
  ///
  /// In en, this message translates to:
  /// **'Your Name'**
  String get yourName;

  /// No description provided for @yourRating.
  ///
  /// In en, this message translates to:
  /// **'Your Rating'**
  String get yourRating;

  /// No description provided for @tellOthersExperience.
  ///
  /// In en, this message translates to:
  /// **'Tell others about your experience...'**
  String get tellOthersExperience;

  /// No description provided for @submitting.
  ///
  /// In en, this message translates to:
  /// **'Submitting...'**
  String get submitting;

  /// No description provided for @submitReview.
  ///
  /// In en, this message translates to:
  /// **'Submit Review'**
  String get submitReview;

  /// No description provided for @poor.
  ///
  /// In en, this message translates to:
  /// **'Poor'**
  String get poor;

  /// No description provided for @fair.
  ///
  /// In en, this message translates to:
  /// **'Fair'**
  String get fair;

  /// No description provided for @good.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get good;

  /// No description provided for @veryGood.
  ///
  /// In en, this message translates to:
  /// **'Very Good'**
  String get veryGood;

  /// No description provided for @excellent.
  ///
  /// In en, this message translates to:
  /// **'Excellent'**
  String get excellent;

  /// No description provided for @managementResponse.
  ///
  /// In en, this message translates to:
  /// **'Management Response'**
  String get managementResponse;

  /// No description provided for @fillNameRatingComment.
  ///
  /// In en, this message translates to:
  /// **'Please fill in your name, rating, and comment.'**
  String get fillNameRatingComment;

  /// No description provided for @reviewSubmittedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Your review has been submitted!'**
  String get reviewSubmittedSuccessfully;

  /// No description provided for @reviewCancelledSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Your review has been cancelled!'**
  String get reviewCancelledSuccessfully;

  /// No description provided for @avgPerson.
  ///
  /// In en, this message translates to:
  /// **'Avg. \${price} per person'**
  String avgPerson(Object price);

  /// No description provided for @night.
  ///
  /// In en, this message translates to:
  /// **' / night'**
  String get night;

  /// No description provided for @noFavoritesYet.
  ///
  /// In en, this message translates to:
  /// **'No favorites yet'**
  String get noFavoritesYet;

  /// No description provided for @startAddingPlaces.
  ///
  /// In en, this message translates to:
  /// **'Start adding places you love'**
  String get startAddingPlaces;

  /// No description provided for @explorePlaces.
  ///
  /// In en, this message translates to:
  /// **'Explore Places'**
  String get explorePlaces;

  /// No description provided for @noPromotionsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No promotions available'**
  String get noPromotionsAvailable;

  /// No description provided for @expiresToday.
  ///
  /// In en, this message translates to:
  /// **'Expires today'**
  String get expiresToday;

  /// No description provided for @expiresTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Expires tomorrow'**
  String get expiresTomorrow;

  /// No description provided for @expiresInDays.
  ///
  /// In en, this message translates to:
  /// **'Expires in {days} days'**
  String expiresInDays(Object days);

  /// No description provided for @expired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get expired;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @codeCopied.
  ///
  /// In en, this message translates to:
  /// **'Code copied: {code}'**
  String codeCopied(Object code);

  /// No description provided for @used.
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get used;

  /// No description provided for @off.
  ///
  /// In en, this message translates to:
  /// **'OFF'**
  String get off;

  /// No description provided for @currencyChangedTo.
  ///
  /// In en, this message translates to:
  /// **'Currency changed to {code}'**
  String currencyChangedTo(Object code);

  /// No description provided for @distanceUnitChangedTo.
  ///
  /// In en, this message translates to:
  /// **'Distance unit changed to {code}'**
  String distanceUnitChangedTo(Object code);

  /// No description provided for @howCanWeHelp.
  ///
  /// In en, this message translates to:
  /// **'How can we help you?'**
  String get howCanWeHelp;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @subject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get subject;

  /// No description provided for @message.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get message;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @enterSubject.
  ///
  /// In en, this message translates to:
  /// **'Enter the subject'**
  String get enterSubject;

  /// No description provided for @enterMessage.
  ///
  /// In en, this message translates to:
  /// **'Enter your message'**
  String get enterMessage;

  /// No description provided for @messageTooShort.
  ///
  /// In en, this message translates to:
  /// **'Message is too short'**
  String get messageTooShort;

  /// No description provided for @messageSentSuccess.
  ///
  /// In en, this message translates to:
  /// **'Your message has been sent successfully, we will contact you soon'**
  String get messageSentSuccess;

  /// No description provided for @failedToSendMessage.
  ///
  /// In en, this message translates to:
  /// **'Failed to send message: {error}'**
  String failedToSendMessage(Object error);

  /// No description provided for @generalInquiry.
  ///
  /// In en, this message translates to:
  /// **'General Inquiry'**
  String get generalInquiry;

  /// No description provided for @bookingIssue.
  ///
  /// In en, this message translates to:
  /// **'Booking Issue'**
  String get bookingIssue;

  /// No description provided for @paymentIssue.
  ///
  /// In en, this message translates to:
  /// **'Payment Issue'**
  String get paymentIssue;

  /// No description provided for @accountIssue.
  ///
  /// In en, this message translates to:
  /// **'Account Issue'**
  String get accountIssue;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @kilometers.
  ///
  /// In en, this message translates to:
  /// **'Kilometers'**
  String get kilometers;

  /// No description provided for @kilometersDesc.
  ///
  /// In en, this message translates to:
  /// **'Kilometer — Metric System'**
  String get kilometersDesc;

  /// No description provided for @miles.
  ///
  /// In en, this message translates to:
  /// **'Miles'**
  String get miles;

  /// No description provided for @milesDesc.
  ///
  /// In en, this message translates to:
  /// **'Mile — Imperial System'**
  String get milesDesc;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @bio.
  ///
  /// In en, this message translates to:
  /// **'Bio'**
  String get bio;

  /// No description provided for @context.
  ///
  /// In en, this message translates to:
  /// **'Context'**
  String get context;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @profileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully'**
  String get profileUpdated;

  /// No description provided for @enterName.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get enterName;

  /// No description provided for @enterEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get enterEmail;

  /// No description provided for @upcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get upcoming;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelled;

  /// No description provided for @bookingReference.
  ///
  /// In en, this message translates to:
  /// **'Booking Reference'**
  String get bookingReference;

  /// No description provided for @bookingDetails.
  ///
  /// In en, this message translates to:
  /// **'Booking Details'**
  String get bookingDetails;

  /// No description provided for @viewDetails.
  ///
  /// In en, this message translates to:
  /// **'View Details'**
  String get viewDetails;

  /// No description provided for @cancelBooking.
  ///
  /// In en, this message translates to:
  /// **'Cancel Booking'**
  String get cancelBooking;

  /// No description provided for @areYouSureCancel.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to cancel your booking at {place}?'**
  String areYouSureCancel(Object place);

  /// No description provided for @noUpcomingBookings.
  ///
  /// In en, this message translates to:
  /// **'No upcoming bookings'**
  String get noUpcomingBookings;

  /// No description provided for @noCompletedBookings.
  ///
  /// In en, this message translates to:
  /// **'No completed bookings'**
  String get noCompletedBookings;

  /// No description provided for @noCancelledBookings.
  ///
  /// In en, this message translates to:
  /// **'No cancelled bookings'**
  String get noCancelledBookings;

  /// No description provided for @exploreToMakeBooking.
  ///
  /// In en, this message translates to:
  /// **'Explore hotels and restaurants to make your first booking!'**
  String get exploreToMakeBooking;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @noTripsYet.
  ///
  /// In en, this message translates to:
  /// **'No trips yet'**
  String get noTripsYet;

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get duration;

  /// No description provided for @price.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get price;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current Password'**
  String get currentPassword;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get newPassword;

  /// No description provided for @confirmNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm New Password'**
  String get confirmNewPassword;

  /// No description provided for @enterCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your current password'**
  String get enterCurrentPassword;

  /// No description provided for @enterNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your new password'**
  String get enterNewPassword;

  /// No description provided for @passwordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed successfully'**
  String get passwordChanged;

  /// No description provided for @privacyPolicyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicyTitle;

  /// No description provided for @privacyPolicyContent.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy\nLast updated: January 2025\n\n1. Information We Collect\nWe collect information you provide directly to us when creating an account or using our services.\n\n2. How We Use Information\nWe use the information we collect to provide and improve our services and send notifications.\n\n3. Information Sharing\nWe do not sell or share your personal information with third parties without your consent.\n\n4. Data Security\nWe take appropriate security measures to protect your information from unauthorized access.\n\n5. Your Rights\nYou have the right to access, correct, or delete your personal data at any time.\n\n6. Contact Us\nIf you have any questions about this Privacy Policy, please contact support.'**
  String get privacyPolicyContent;

  /// No description provided for @termsOfServiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfServiceTitle;

  /// No description provided for @termsOfServiceContent.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service\nLast updated: January 2025\n\n1. Acceptance of Terms\nBy using our application, you agree to comply with these terms and conditions.\n\n2. Use of Service\nThe service must be used for legal purposes only. Any illegal activity is strictly prohibited.\n\n3. Account Creation\nYou are responsible for maintaining the confidentiality of your account credentials and for all activities that occur under your account.\n\n4. Intellectual Property\nAll content and materials within the application are protected by intellectual property rights.\n\n5. Disclaimer of Liability\nWe are not responsible for any damages resulting from the use of or inability to use our services.\n\n6. Modifications\nWe reserve the right to modify these terms at any time with prior notice to users.\n\n7. Termination\nWe reserve the right to terminate or suspend your account in the event of a violation of these terms.'**
  String get termsOfServiceContent;

  /// No description provided for @faqs.
  ///
  /// In en, this message translates to:
  /// **'Frequently Asked Questions'**
  String get faqs;

  /// No description provided for @faq1Q.
  ///
  /// In en, this message translates to:
  /// **'How do I book a trip?'**
  String get faq1Q;

  /// No description provided for @faq1A.
  ///
  /// In en, this message translates to:
  /// **'Open the app, select your destination, tap the Book button, and follow the steps.'**
  String get faq1A;

  /// No description provided for @faq2Q.
  ///
  /// In en, this message translates to:
  /// **'How do I change my payment method?'**
  String get faq2Q;

  /// No description provided for @faq2A.
  ///
  /// In en, this message translates to:
  /// **'Go to Settings, then Payment Methods, and add your new card.'**
  String get faq2A;

  /// No description provided for @faq3Q.
  ///
  /// In en, this message translates to:
  /// **'How do I contact support?'**
  String get faq3Q;

  /// No description provided for @faq3A.
  ///
  /// In en, this message translates to:
  /// **'You can reach us via the Contact Support page or by email.'**
  String get faq3A;

  /// No description provided for @faq4Q.
  ///
  /// In en, this message translates to:
  /// **'How do I request a refund?'**
  String get faq4Q;

  /// No description provided for @faq4A.
  ///
  /// In en, this message translates to:
  /// **'You can request a refund within 24 hours of the trip by contacting our support team.'**
  String get faq4A;

  /// No description provided for @faq5Q.
  ///
  /// In en, this message translates to:
  /// **'Is the app available in my country?'**
  String get faq5Q;

  /// No description provided for @faq5A.
  ///
  /// In en, this message translates to:
  /// **'The app is available in most countries. Check the supported countries page for more details.'**
  String get faq5A;

  /// No description provided for @notificationPreferences.
  ///
  /// In en, this message translates to:
  /// **'Notification Preferences'**
  String get notificationPreferences;

  /// No description provided for @pushNotificationsDesc.
  ///
  /// In en, this message translates to:
  /// **'Receive app notifications on your device'**
  String get pushNotificationsDesc;

  /// No description provided for @tripUpdatesDesc.
  ///
  /// In en, this message translates to:
  /// **'Get notified about your trip status and changes'**
  String get tripUpdatesDesc;

  /// No description provided for @promotionsDesc.
  ///
  /// In en, this message translates to:
  /// **'Receive special offers and discounts'**
  String get promotionsDesc;

  /// No description provided for @notificationsDisabledNote.
  ///
  /// In en, this message translates to:
  /// **'Notifications are disabled — enable Push Notifications first.'**
  String get notificationsDisabledNote;

  /// No description provided for @whereTo.
  ///
  /// In en, this message translates to:
  /// **'Where to?'**
  String get whereTo;

  /// No description provided for @noResultsFor.
  ///
  /// In en, this message translates to:
  /// **'No results for \"{query}\"'**
  String noResultsFor(Object query);

  /// No description provided for @openTime.
  ///
  /// In en, this message translates to:
  /// **'Open: 9:00 AM – 6:00 PM'**
  String get openTime;

  /// No description provided for @viewOnMap.
  ///
  /// In en, this message translates to:
  /// **'View on Map'**
  String get viewOnMap;

  /// No description provided for @bookTicket.
  ///
  /// In en, this message translates to:
  /// **'Book Ticket'**
  String get bookTicket;

  /// No description provided for @ticketBookedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Ticket booked successfully!'**
  String get ticketBookedSuccessfully;

  /// No description provided for @participants.
  ///
  /// In en, this message translates to:
  /// **'Participants'**
  String get participants;

  /// No description provided for @addToTrip.
  ///
  /// In en, this message translates to:
  /// **'Add to Trip'**
  String get addToTrip;

  /// No description provided for @bookTour.
  ///
  /// In en, this message translates to:
  /// **'Book Tour'**
  String get bookTour;

  /// No description provided for @person.
  ///
  /// In en, this message translates to:
  /// **' / person'**
  String get person;

  /// No description provided for @ticket.
  ///
  /// In en, this message translates to:
  /// **' / ticket'**
  String get ticket;

  /// No description provided for @hours.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get hours;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @businessPortal.
  ///
  /// In en, this message translates to:
  /// **'Business Portal'**
  String get businessPortal;

  /// No description provided for @manageBusinessEase.
  ///
  /// In en, this message translates to:
  /// **'Manage your business with ease'**
  String get manageBusinessEase;

  /// No description provided for @businessEmail.
  ///
  /// In en, this message translates to:
  /// **'Business Email'**
  String get businessEmail;

  /// No description provided for @signInDashboard.
  ///
  /// In en, this message translates to:
  /// **'Sign In to Dashboard'**
  String get signInDashboard;

  /// No description provided for @dashboardTypeAutoDetect.
  ///
  /// In en, this message translates to:
  /// **'Your dashboard type (Hotel/Restaurant) is automatically detected from your registered email.'**
  String get dashboardTypeAutoDetect;

  /// No description provided for @occupancy.
  ///
  /// In en, this message translates to:
  /// **'Occupancy'**
  String get occupancy;

  /// No description provided for @revenue.
  ///
  /// In en, this message translates to:
  /// **'Revenue'**
  String get revenue;

  /// No description provided for @checkInsToday.
  ///
  /// In en, this message translates to:
  /// **'Check-ins Today'**
  String get checkInsToday;

  /// No description provided for @todaysOverview.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Overview'**
  String get todaysOverview;

  /// No description provided for @recentBookings.
  ///
  /// In en, this message translates to:
  /// **'Recent Bookings'**
  String get recentBookings;

  /// No description provided for @roomAvailability.
  ///
  /// In en, this message translates to:
  /// **'Room Availability'**
  String get roomAvailability;

  /// No description provided for @manageRoomsPricing.
  ///
  /// In en, this message translates to:
  /// **'Manage your rooms and pricing'**
  String get manageRoomsPricing;

  /// No description provided for @pendingActions.
  ///
  /// In en, this message translates to:
  /// **'Pending Actions'**
  String get pendingActions;

  /// No description provided for @available.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get available;

  /// No description provided for @bookingRequests.
  ///
  /// In en, this message translates to:
  /// **'Booking Requests'**
  String get bookingRequests;

  /// No description provided for @needApproval.
  ///
  /// In en, this message translates to:
  /// **'Need your approval'**
  String get needApproval;

  /// No description provided for @stats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get stats;

  /// No description provided for @manage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get manage;

  /// No description provided for @searchBookings.
  ///
  /// In en, this message translates to:
  /// **'Search bookings...'**
  String get searchBookings;

  /// No description provided for @noBookingsFound.
  ///
  /// In en, this message translates to:
  /// **'No bookings found'**
  String get noBookingsFound;

  /// No description provided for @confirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get confirmed;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pending;

  /// No description provided for @declined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get declined;

  /// No description provided for @reservations.
  ///
  /// In en, this message translates to:
  /// **'Reservations'**
  String get reservations;

  /// No description provided for @averageRating.
  ///
  /// In en, this message translates to:
  /// **'Avg Rating'**
  String get averageRating;

  /// No description provided for @tableTurnover.
  ///
  /// In en, this message translates to:
  /// **'Table Turnover'**
  String get tableTurnover;

  /// No description provided for @performanceDetails.
  ///
  /// In en, this message translates to:
  /// **'Performance Details'**
  String get performanceDetails;

  /// No description provided for @newGuests.
  ///
  /// In en, this message translates to:
  /// **'New Guests'**
  String get newGuests;

  /// No description provided for @cancellations.
  ///
  /// In en, this message translates to:
  /// **'Cancellations'**
  String get cancellations;

  /// No description provided for @avgStayDuration.
  ///
  /// In en, this message translates to:
  /// **'Avg Stay Duration'**
  String get avgStayDuration;

  /// No description provided for @topRoomType.
  ///
  /// In en, this message translates to:
  /// **'Top Room Type'**
  String get topRoomType;

  /// No description provided for @avgPartySize.
  ///
  /// In en, this message translates to:
  /// **'Avg Party Size'**
  String get avgPartySize;

  /// No description provided for @topItemOrdered.
  ///
  /// In en, this message translates to:
  /// **'Top Item Ordered'**
  String get topItemOrdered;

  /// No description provided for @recentActivity.
  ///
  /// In en, this message translates to:
  /// **'Recent Activity'**
  String get recentActivity;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This Week'**
  String get thisWeek;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'This Month'**
  String get thisMonth;

  /// No description provided for @thisYear.
  ///
  /// In en, this message translates to:
  /// **'This Year'**
  String get thisYear;

  /// No description provided for @guests.
  ///
  /// In en, this message translates to:
  /// **'{count} guests'**
  String guests(Object count);

  /// No description provided for @nights.
  ///
  /// In en, this message translates to:
  /// **'{count} nights'**
  String nights(Object count);

  /// No description provided for @todaysRevenue.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Rev.'**
  String get todaysRevenue;

  /// No description provided for @covers.
  ///
  /// In en, this message translates to:
  /// **'Covers'**
  String get covers;

  /// No description provided for @activity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get activity;

  /// No description provided for @bookingUpdate.
  ///
  /// In en, this message translates to:
  /// **'Booking Update'**
  String get bookingUpdate;

  /// No description provided for @allStep.
  ///
  /// In en, this message translates to:
  /// **'ONE LAST\nSTEP'**
  String get allStep;

  /// No description provided for @howUseApp.
  ///
  /// In en, this message translates to:
  /// **'How will you be using the app?'**
  String get howUseApp;

  /// No description provided for @travelerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Discover and book hotels, restaurants, and experiences around the world.'**
  String get travelerSubtitle;

  /// No description provided for @businessOwner.
  ///
  /// In en, this message translates to:
  /// **'Business Owner'**
  String get businessOwner;

  /// No description provided for @businessOwnerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'List and manage your hotel, restaurant, or venue. You can still book as a regular traveler.'**
  String get businessOwnerSubtitle;

  /// No description provided for @businessSetupNote.
  ///
  /// In en, this message translates to:
  /// **'You\'ll set up your business details in the next step. Your account also works as a regular traveler account.'**
  String get businessSetupNote;

  /// No description provided for @continueBusinessSetup.
  ///
  /// In en, this message translates to:
  /// **'Continue to Business Setup'**
  String get continueBusinessSetup;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStarted;

  /// No description provided for @markAllAsRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get markAllAsRead;

  /// No description provided for @noNotificationsYet.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get noNotificationsYet;

  /// No description provided for @reviewsAndReplies.
  ///
  /// In en, this message translates to:
  /// **'Reviews & Replies'**
  String get reviewsAndReplies;

  /// No description provided for @needsReply.
  ///
  /// In en, this message translates to:
  /// **'Needs Reply ({count})'**
  String needsReply(Object count);

  /// No description provided for @repliedCount.
  ///
  /// In en, this message translates to:
  /// **'Replied ({count})'**
  String repliedCount(Object count);

  /// No description provided for @newReviewsBadge.
  ///
  /// In en, this message translates to:
  /// **'{count} new'**
  String newReviewsBadge(Object count);

  /// No description provided for @replyTo.
  ///
  /// In en, this message translates to:
  /// **'Reply to {name}'**
  String replyTo(Object name);

  /// No description provided for @postReply.
  ///
  /// In en, this message translates to:
  /// **'Post Reply'**
  String get postReply;

  /// No description provided for @updateReply.
  ///
  /// In en, this message translates to:
  /// **'Update Reply'**
  String get updateReply;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @replyPostedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Reply posted successfully'**
  String get replyPostedSuccessfully;

  /// No description provided for @replyUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Reply updated successfully'**
  String get replyUpdatedSuccessfully;

  /// No description provided for @writeProfessionalReply.
  ///
  /// In en, this message translates to:
  /// **'Write your professional reply...'**
  String get writeProfessionalReply;

  /// No description provided for @allReviewsReplied.
  ///
  /// In en, this message translates to:
  /// **'All reviews have been replied to!'**
  String get allReviewsReplied;

  /// No description provided for @noRepliedReviews.
  ///
  /// In en, this message translates to:
  /// **'No replied reviews yet'**
  String get noRepliedReviews;

  /// No description provided for @unreadCount.
  ///
  /// In en, this message translates to:
  /// **'{count} unread'**
  String unreadCount(Object count);

  /// No description provided for @markAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get markAllRead;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications here'**
  String get noNotifications;

  /// No description provided for @minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}m ago'**
  String minutesAgo(Object count);

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}h ago'**
  String hoursAgo(Object count);

  /// No description provided for @daysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}d ago'**
  String daysAgo(Object count);

  /// No description provided for @businessProfile.
  ///
  /// In en, this message translates to:
  /// **'Business Profile'**
  String get businessProfile;

  /// No description provided for @basicInformation.
  ///
  /// In en, this message translates to:
  /// **'Basic Information'**
  String get basicInformation;

  /// No description provided for @businessName.
  ///
  /// In en, this message translates to:
  /// **'Business Name'**
  String get businessName;

  /// No description provided for @pricePerNightWithCurrency.
  ///
  /// In en, this message translates to:
  /// **'Price per Night (\$)'**
  String get pricePerNightWithCurrency;

  /// No description provided for @avgPricePerPersonWithCurrency.
  ///
  /// In en, this message translates to:
  /// **'Avg Price per Person (\$)'**
  String get avgPricePerPersonWithCurrency;

  /// No description provided for @contactInformation.
  ///
  /// In en, this message translates to:
  /// **'Contact Information'**
  String get contactInformation;

  /// No description provided for @website.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get website;

  /// No description provided for @amenitiesAndFeatures.
  ///
  /// In en, this message translates to:
  /// **'Amenities & Features'**
  String get amenitiesAndFeatures;

  /// No description provided for @workingHours.
  ///
  /// In en, this message translates to:
  /// **'Working Hours'**
  String get workingHours;

  /// No description provided for @closedLabel.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get closedLabel;

  /// No description provided for @yourBusinessName.
  ///
  /// In en, this message translates to:
  /// **'Your Business Name'**
  String get yourBusinessName;

  /// No description provided for @monday.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get monday;

  /// No description provided for @tuesday.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get tuesday;

  /// No description provided for @wednesday.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get wednesday;

  /// No description provided for @thursday.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get thursday;

  /// No description provided for @friday.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get friday;

  /// No description provided for @saturday.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get saturday;

  /// No description provided for @sunday.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get sunday;

  /// No description provided for @freeWiFi.
  ///
  /// In en, this message translates to:
  /// **'Free WiFi'**
  String get freeWiFi;

  /// No description provided for @parking.
  ///
  /// In en, this message translates to:
  /// **'Parking'**
  String get parking;

  /// No description provided for @pool.
  ///
  /// In en, this message translates to:
  /// **'Pool'**
  String get pool;

  /// No description provided for @gym.
  ///
  /// In en, this message translates to:
  /// **'Gym'**
  String get gym;

  /// No description provided for @spa.
  ///
  /// In en, this message translates to:
  /// **'Spa'**
  String get spa;

  /// No description provided for @roomService.
  ///
  /// In en, this message translates to:
  /// **'Room Service'**
  String get roomService;

  /// No description provided for @airportShuttle.
  ///
  /// In en, this message translates to:
  /// **'Airport Shuttle'**
  String get airportShuttle;

  /// No description provided for @petFriendly.
  ///
  /// In en, this message translates to:
  /// **'Pet Friendly'**
  String get petFriendly;

  /// No description provided for @bar.
  ///
  /// In en, this message translates to:
  /// **'Bar'**
  String get bar;

  /// No description provided for @outdoorSeating.
  ///
  /// In en, this message translates to:
  /// **'Outdoor Seating'**
  String get outdoorSeating;

  /// No description provided for @privateRoom.
  ///
  /// In en, this message translates to:
  /// **'Private Room'**
  String get privateRoom;

  /// No description provided for @takeaway.
  ///
  /// In en, this message translates to:
  /// **'Takeaway'**
  String get takeaway;

  /// No description provided for @delivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get delivery;

  /// No description provided for @valetParking.
  ///
  /// In en, this message translates to:
  /// **'Valet Parking'**
  String get valetParking;

  /// No description provided for @liveMusic.
  ///
  /// In en, this message translates to:
  /// **'Live Music'**
  String get liveMusic;

  /// No description provided for @familyFriendly.
  ///
  /// In en, this message translates to:
  /// **'Family Friendly'**
  String get familyFriendly;

  /// No description provided for @halal.
  ///
  /// In en, this message translates to:
  /// **'Halal'**
  String get halal;

  /// No description provided for @vegetarianMenu.
  ///
  /// In en, this message translates to:
  /// **'Vegetarian Menu'**
  String get vegetarianMenu;

  /// No description provided for @bookingInfo.
  ///
  /// In en, this message translates to:
  /// **'Booking Info'**
  String get bookingInfo;

  /// No description provided for @stayDetails.
  ///
  /// In en, this message translates to:
  /// **'Stay Details'**
  String get stayDetails;

  /// No description provided for @roomTable.
  ///
  /// In en, this message translates to:
  /// **'Room / Table'**
  String get roomTable;

  /// No description provided for @notAssigned.
  ///
  /// In en, this message translates to:
  /// **'Not assigned'**
  String get notAssigned;

  /// No description provided for @notSpecified.
  ///
  /// In en, this message translates to:
  /// **'Not specified'**
  String get notSpecified;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @bookedOn.
  ///
  /// In en, this message translates to:
  /// **'Booked On'**
  String get bookedOn;

  /// No description provided for @bookingIdCopied.
  ///
  /// In en, this message translates to:
  /// **'Booking ID copied!'**
  String get bookingIdCopied;

  /// No description provided for @bookingId.
  ///
  /// In en, this message translates to:
  /// **'Booking ID'**
  String get bookingId;

  /// No description provided for @goBack.
  ///
  /// In en, this message translates to:
  /// **'Go Back'**
  String get goBack;

  /// No description provided for @method.
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get method;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @manageBooking.
  ///
  /// In en, this message translates to:
  /// **'Manage Booking'**
  String get manageBooking;

  /// No description provided for @confirmAction.
  ///
  /// In en, this message translates to:
  /// **'Confirm Action'**
  String get confirmAction;

  /// No description provided for @confirmActionPrompt.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to {action} this booking?'**
  String confirmActionPrompt(Object action);

  /// No description provided for @actionSuccess.
  ///
  /// In en, this message translates to:
  /// **'Booking {action} successfully'**
  String actionSuccess(Object action);

  /// No description provided for @actions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get actions;

  /// No description provided for @messageCustomer.
  ///
  /// In en, this message translates to:
  /// **'Message Customer'**
  String get messageCustomer;

  /// No description provided for @sendMessageTo.
  ///
  /// In en, this message translates to:
  /// **'Send a message to {name}'**
  String sendMessageTo(Object name);

  /// No description provided for @typeMessageHere.
  ///
  /// In en, this message translates to:
  /// **'Type your message here...'**
  String get typeMessageHere;

  /// No description provided for @sending.
  ///
  /// In en, this message translates to:
  /// **'Sending...'**
  String get sending;

  /// No description provided for @sendMessage.
  ///
  /// In en, this message translates to:
  /// **'Send Message'**
  String get sendMessage;

  /// No description provided for @confirmBookingLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm Booking'**
  String get confirmBookingLabel;

  /// No description provided for @acceptReservationRequest.
  ///
  /// In en, this message translates to:
  /// **'Accept this reservation request'**
  String get acceptReservationRequest;

  /// No description provided for @rejectBookingLabel.
  ///
  /// In en, this message translates to:
  /// **'Reject Booking'**
  String get rejectBookingLabel;

  /// No description provided for @declineReservationRequest.
  ///
  /// In en, this message translates to:
  /// **'Decline this reservation request'**
  String get declineReservationRequest;

  /// No description provided for @markAsCompletedLabel.
  ///
  /// In en, this message translates to:
  /// **'Mark as Completed'**
  String get markAsCompletedLabel;

  /// No description provided for @guestCheckedOut.
  ///
  /// In en, this message translates to:
  /// **'Guest has checked out / visit done'**
  String get guestCheckedOut;

  /// No description provided for @cancelBookingLabel.
  ///
  /// In en, this message translates to:
  /// **'Cancel Booking'**
  String get cancelBookingLabel;

  /// No description provided for @cancelConfirmedReservation.
  ///
  /// In en, this message translates to:
  /// **'Cancel this confirmed reservation'**
  String get cancelConfirmedReservation;

  /// No description provided for @currentStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Current Status: {status}'**
  String currentStatusLabel(Object status);

  /// No description provided for @bookingClosed.
  ///
  /// In en, this message translates to:
  /// **'This booking is closed. No further actions available.'**
  String get bookingClosed;

  /// No description provided for @waitingForApproval.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your approval'**
  String get waitingForApproval;

  /// No description provided for @canCompleteOrCancel.
  ///
  /// In en, this message translates to:
  /// **'You can complete or cancel this booking'**
  String get canCompleteOrCancel;

  /// No description provided for @newLabel.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newLabel;

  /// No description provided for @allPromotions.
  ///
  /// In en, this message translates to:
  /// **'All Promotions'**
  String get allPromotions;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @expiringSoon.
  ///
  /// In en, this message translates to:
  /// **'Expiring Soon'**
  String get expiringSoon;

  /// No description provided for @totalUses.
  ///
  /// In en, this message translates to:
  /// **'Total Uses'**
  String get totalUses;

  /// No description provided for @expiredStatus.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get expiredStatus;

  /// No description provided for @expiringStatus.
  ///
  /// In en, this message translates to:
  /// **'Expiring'**
  String get expiringStatus;

  /// No description provided for @uses.
  ///
  /// In en, this message translates to:
  /// **'{count} uses'**
  String uses(Object count);

  /// No description provided for @newPromotion.
  ///
  /// In en, this message translates to:
  /// **'New Promotion'**
  String get newPromotion;

  /// No description provided for @editPromotion.
  ///
  /// In en, this message translates to:
  /// **'Edit Promotion'**
  String get editPromotion;

  /// No description provided for @promotionTitle.
  ///
  /// In en, this message translates to:
  /// **'Promotion Title'**
  String get promotionTitle;

  /// No description provided for @discountHint.
  ///
  /// In en, this message translates to:
  /// **'Discount (e.g. 20%)'**
  String get discountHint;

  /// No description provided for @createPromotion.
  ///
  /// In en, this message translates to:
  /// **'Create Promotion'**
  String get createPromotion;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @goodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning,'**
  String get goodMorning;

  /// No description provided for @checkIns.
  ///
  /// In en, this message translates to:
  /// **'Check-ins'**
  String get checkIns;

  /// No description provided for @checkOuts.
  ///
  /// In en, this message translates to:
  /// **'Check-outs'**
  String get checkOuts;

  /// No description provided for @rating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get rating;

  /// No description provided for @latestReservations.
  ///
  /// In en, this message translates to:
  /// **'latest reservations'**
  String get latestReservations;

  /// No description provided for @noRoomAvailabilityData.
  ///
  /// In en, this message translates to:
  /// **'No room availability data'**
  String get noRoomAvailabilityData;

  /// No description provided for @newReviewsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} New Reviews'**
  String newReviewsCount(Object count);

  /// No description provided for @withoutResponse.
  ///
  /// In en, this message translates to:
  /// **'{count} without response'**
  String withoutResponse(Object count);

  /// No description provided for @updatePromotions.
  ///
  /// In en, this message translates to:
  /// **'Update Promotions'**
  String get updatePromotions;

  /// No description provided for @promotionsExpiringSoon.
  ///
  /// In en, this message translates to:
  /// **'{count} promotions expiring soon'**
  String promotionsExpiringSoon(Object count);

  /// No description provided for @tables.
  ///
  /// In en, this message translates to:
  /// **'Tables'**
  String get tables;

  /// No description provided for @menuUpdated.
  ///
  /// In en, this message translates to:
  /// **'Menu updated successfully!'**
  String get menuUpdated;

  /// No description provided for @todaysSchedule.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Schedule'**
  String get todaysSchedule;

  /// No description provided for @recentReservations.
  ///
  /// In en, this message translates to:
  /// **'Recent Reservations'**
  String get recentReservations;

  /// No description provided for @tableStatus.
  ///
  /// In en, this message translates to:
  /// **'Table Status'**
  String get tableStatus;

  /// No description provided for @serviceLabel.
  ///
  /// In en, this message translates to:
  /// **'{type} Service'**
  String serviceLabel(Object type);

  /// No description provided for @estimatesNote.
  ///
  /// In en, this message translates to:
  /// **'Estimates from active bookings'**
  String get estimatesNote;

  /// No description provided for @showLess.
  ///
  /// In en, this message translates to:
  /// **'Show Less'**
  String get showLess;

  /// No description provided for @showAllCount.
  ///
  /// In en, this message translates to:
  /// **'Show All {count} Reservations'**
  String showAllCount(Object count);

  /// No description provided for @reserved.
  ///
  /// In en, this message translates to:
  /// **'Reserved'**
  String get reserved;

  /// No description provided for @occupied.
  ///
  /// In en, this message translates to:
  /// **'Occupied'**
  String get occupied;

  /// No description provided for @na.
  ///
  /// In en, this message translates to:
  /// **'N/A'**
  String get na;

  /// No description provided for @reservationRequests.
  ///
  /// In en, this message translates to:
  /// **'Reservation Requests'**
  String get reservationRequests;

  /// No description provided for @waitingForConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Waiting for confirmation'**
  String get waitingForConfirmation;

  /// No description provided for @checkCustomerFeedback.
  ///
  /// In en, this message translates to:
  /// **'Check customer feedback'**
  String get checkCustomerFeedback;

  /// No description provided for @updateMenu.
  ///
  /// In en, this message translates to:
  /// **'Update Menu'**
  String get updateMenu;

  /// No description provided for @updateSuggested.
  ///
  /// In en, this message translates to:
  /// **'Update suggested'**
  String get updateSuggested;

  /// No description provided for @lastUpdatedRecently.
  ///
  /// In en, this message translates to:
  /// **'Last updated recently'**
  String get lastUpdatedRecently;

  /// No description provided for @itemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} items'**
  String itemsCount(Object count);

  /// No description provided for @addNewItem.
  ///
  /// In en, this message translates to:
  /// **'Add New Item'**
  String get addNewItem;

  /// No description provided for @itemName.
  ///
  /// In en, this message translates to:
  /// **'Item Name'**
  String get itemName;

  /// No description provided for @addItem.
  ///
  /// In en, this message translates to:
  /// **'Add Item'**
  String get addItem;

  /// No description provided for @saveMenu.
  ///
  /// In en, this message translates to:
  /// **'Save Menu'**
  String get saveMenu;

  /// No description provided for @starter.
  ///
  /// In en, this message translates to:
  /// **'Starter'**
  String get starter;

  /// No description provided for @main.
  ///
  /// In en, this message translates to:
  /// **'Main'**
  String get main;

  /// No description provided for @dessert.
  ///
  /// In en, this message translates to:
  /// **'Dessert'**
  String get dessert;

  /// No description provided for @drink.
  ///
  /// In en, this message translates to:
  /// **'Drink'**
  String get drink;

  /// No description provided for @special.
  ///
  /// In en, this message translates to:
  /// **'Special'**
  String get special;

  /// No description provided for @reservationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reservations'**
  String get reservationsTitle;

  /// No description provided for @searchReservationsHint.
  ///
  /// In en, this message translates to:
  /// **'Search by guest name or reservation ID...'**
  String get searchReservationsHint;

  /// No description provided for @noReservationsWithStatus.
  ///
  /// In en, this message translates to:
  /// **'No {status} reservations'**
  String noReservationsWithStatus(Object status);

  /// No description provided for @refLabel.
  ///
  /// In en, this message translates to:
  /// **'Ref: {ref}'**
  String refLabel(Object ref);

  /// No description provided for @decline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get decline;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @reservationStatusUpdated.
  ///
  /// In en, this message translates to:
  /// **'Reservation {status}'**
  String reservationStatusUpdated(Object status);

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// No description provided for @selectDateSessionTicketError.
  ///
  /// In en, this message translates to:
  /// **'Please complete the booking details.'**
  String get selectDateSessionTicketError;

  /// No description provided for @specialRequests.
  ///
  /// In en, this message translates to:
  /// **'Special Requests'**
  String get specialRequests;

  /// No description provided for @paymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment Method'**
  String get paymentMethod;

  /// No description provided for @bookTickets.
  ///
  /// In en, this message translates to:
  /// **'Book Tickets'**
  String get bookTickets;

  /// No description provided for @dateTime.
  ///
  /// In en, this message translates to:
  /// **'Date & Time'**
  String get dateTime;

  /// No description provided for @visitDate.
  ///
  /// In en, this message translates to:
  /// **'Visit Date'**
  String get visitDate;

  /// No description provided for @selectVisitDate.
  ///
  /// In en, this message translates to:
  /// **'Select visit date'**
  String get selectVisitDate;

  /// No description provided for @chooseVisitDate.
  ///
  /// In en, this message translates to:
  /// **'Choose visit date'**
  String get chooseVisitDate;

  /// No description provided for @selectSession.
  ///
  /// In en, this message translates to:
  /// **'Select Session'**
  String get selectSession;

  /// No description provided for @selectDateFirstSessions.
  ///
  /// In en, this message translates to:
  /// **'Select a date first to see sessions'**
  String get selectDateFirstSessions;

  /// No description provided for @full.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get full;

  /// No description provided for @morning.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get morning;

  /// No description provided for @midMorning.
  ///
  /// In en, this message translates to:
  /// **'Mid-Morning'**
  String get midMorning;

  /// No description provided for @afternoon.
  ///
  /// In en, this message translates to:
  /// **'Afternoon'**
  String get afternoon;

  /// No description provided for @lateAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Late Afternoon'**
  String get lateAfternoon;

  /// No description provided for @evening.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get evening;

  /// No description provided for @selectTickets.
  ///
  /// In en, this message translates to:
  /// **'Select Tickets'**
  String get selectTickets;

  /// No description provided for @adult.
  ///
  /// In en, this message translates to:
  /// **'Adult'**
  String get adult;

  /// No description provided for @ages13Plus.
  ///
  /// In en, this message translates to:
  /// **'Ages 13+'**
  String get ages13Plus;

  /// No description provided for @child.
  ///
  /// In en, this message translates to:
  /// **'Child'**
  String get child;

  /// No description provided for @ages3To12.
  ///
  /// In en, this message translates to:
  /// **'Ages 3–12'**
  String get ages3To12;

  /// No description provided for @senior.
  ///
  /// In en, this message translates to:
  /// **'Senior'**
  String get senior;

  /// No description provided for @ages60Plus.
  ///
  /// In en, this message translates to:
  /// **'Ages 60+'**
  String get ages60Plus;

  /// No description provided for @serviceFeeWithPct.
  ///
  /// In en, this message translates to:
  /// **'Service fee (5%)'**
  String get serviceFeeWithPct;

  /// No description provided for @leadVisitor.
  ///
  /// In en, this message translates to:
  /// **'Lead Visitor'**
  String get leadVisitor;

  /// No description provided for @emailTicketHint.
  ///
  /// In en, this message translates to:
  /// **'Email — Tickets will be sent here'**
  String get emailTicketHint;

  /// No description provided for @ticketQrNote.
  ///
  /// In en, this message translates to:
  /// **'Tickets will be sent to your email as a QR code. Please present it at the entrance.'**
  String get ticketQrNote;

  /// No description provided for @bookingSummary.
  ///
  /// In en, this message translates to:
  /// **'Booking Summary'**
  String get bookingSummary;

  /// No description provided for @subtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get subtotal;

  /// No description provided for @serviceFee.
  ///
  /// In en, this message translates to:
  /// **'Service fee'**
  String get serviceFee;

  /// No description provided for @freeCancellationNote.
  ///
  /// In en, this message translates to:
  /// **'Free cancellation up to 24 hours before your visit'**
  String get freeCancellationNote;

  /// No description provided for @continueToTickets.
  ///
  /// In en, this message translates to:
  /// **'Continue to Tickets'**
  String get continueToTickets;

  /// No description provided for @continueToYourInfo.
  ///
  /// In en, this message translates to:
  /// **'Continue to Your Info'**
  String get continueToYourInfo;

  /// No description provided for @reviewBooking.
  ///
  /// In en, this message translates to:
  /// **'Review Booking'**
  String get reviewBooking;

  /// No description provided for @proceedToPayment.
  ///
  /// In en, this message translates to:
  /// **'Proceed to Payment'**
  String get proceedToPayment;

  /// No description provided for @selectDateError.
  ///
  /// In en, this message translates to:
  /// **'Please select a visit date in Step 1.'**
  String get selectDateError;

  /// No description provided for @selectSessionError.
  ///
  /// In en, this message translates to:
  /// **'Please select a session in Step 1.'**
  String get selectSessionError;

  /// No description provided for @selectTicketError.
  ///
  /// In en, this message translates to:
  /// **'Please select at least one ticket in Step 2.'**
  String get selectTicketError;

  /// No description provided for @completeLeadVisitorError.
  ///
  /// In en, this message translates to:
  /// **'Please complete all lead visitor fields in Step 3.'**
  String get completeLeadVisitorError;

  /// No description provided for @yourInfo.
  ///
  /// In en, this message translates to:
  /// **'Your Info'**
  String get yourInfo;

  /// No description provided for @review.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get review;

  /// No description provided for @bookHotel.
  ///
  /// In en, this message translates to:
  /// **'Book Hotel'**
  String get bookHotel;

  /// No description provided for @dates.
  ///
  /// In en, this message translates to:
  /// **'Dates'**
  String get dates;

  /// No description provided for @roomAndGuests.
  ///
  /// In en, this message translates to:
  /// **'Room & Guests'**
  String get roomAndGuests;

  /// No description provided for @checkIn.
  ///
  /// In en, this message translates to:
  /// **'Check-in'**
  String get checkIn;

  /// No description provided for @checkOut.
  ///
  /// In en, this message translates to:
  /// **'Check-out'**
  String get checkOut;

  /// No description provided for @selectCheckInDate.
  ///
  /// In en, this message translates to:
  /// **'Select check-in date'**
  String get selectCheckInDate;

  /// No description provided for @selectCheckOutDate.
  ///
  /// In en, this message translates to:
  /// **'Select check-out date'**
  String get selectCheckOutDate;

  /// No description provided for @roomType.
  ///
  /// In en, this message translates to:
  /// **'Room Type'**
  String get roomType;

  /// No description provided for @guestsAndRooms.
  ///
  /// In en, this message translates to:
  /// **'Guests & Rooms'**
  String get guestsAndRooms;

  /// No description provided for @unavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get unavailable;

  /// No description provided for @left.
  ///
  /// In en, this message translates to:
  /// **'left'**
  String get left;

  /// No description provided for @sleeps.
  ///
  /// In en, this message translates to:
  /// **'Sleeps'**
  String get sleeps;

  /// No description provided for @nightsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} nights'**
  String nightsCount(Object count);

  /// No description provided for @noRoomTypesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No room types are available for this hotel.'**
  String get noRoomTypesAvailable;

  /// No description provided for @emailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get emailAddress;

  /// No description provided for @specialRequestsOptional.
  ///
  /// In en, this message translates to:
  /// **'Any special requests? (optional)'**
  String get specialRequestsOptional;

  /// No description provided for @requests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get requests;

  /// No description provided for @taxesAndFees.
  ///
  /// In en, this message translates to:
  /// **'Taxes & fees (12%)'**
  String get taxesAndFees;

  /// No description provided for @freeCancellationBeforeCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Free cancellation before check-in date'**
  String get freeCancellationBeforeCheckIn;

  /// No description provided for @continueToRoomGuests.
  ///
  /// In en, this message translates to:
  /// **'Continue to Room & Guests'**
  String get continueToRoomGuests;

  /// No description provided for @proceedToPaymentWithTotal.
  ///
  /// In en, this message translates to:
  /// **'Proceed to Payment · {total}'**
  String proceedToPaymentWithTotal(Object total);

  /// No description provided for @selectDate.
  ///
  /// In en, this message translates to:
  /// **'Select date'**
  String get selectDate;

  /// No description provided for @numberOfGuests.
  ///
  /// In en, this message translates to:
  /// **'Number of Guests'**
  String get numberOfGuests;

  /// No description provided for @seatingPreference.
  ///
  /// In en, this message translates to:
  /// **'Seating Preference'**
  String get seatingPreference;

  /// No description provided for @occasionOptional.
  ///
  /// In en, this message translates to:
  /// **'Occasion (Optional)'**
  String get occasionOptional;

  /// No description provided for @availableTimes.
  ///
  /// In en, this message translates to:
  /// **'Available Times'**
  String get availableTimes;

  /// No description provided for @selectDateFirstTimes.
  ///
  /// In en, this message translates to:
  /// **'Select a date first to see available times'**
  String get selectDateFirstTimes;

  /// No description provided for @chooseDate.
  ///
  /// In en, this message translates to:
  /// **'Choose a date'**
  String get chooseDate;

  /// No description provided for @indoor.
  ///
  /// In en, this message translates to:
  /// **'Indoor'**
  String get indoor;

  /// No description provided for @outdoor.
  ///
  /// In en, this message translates to:
  /// **'Outdoor'**
  String get outdoor;

  /// No description provided for @birthday.
  ///
  /// In en, this message translates to:
  /// **'Birthday'**
  String get birthday;

  /// No description provided for @anniversary.
  ///
  /// In en, this message translates to:
  /// **'Anniversary'**
  String get anniversary;

  /// No description provided for @businessDinner.
  ///
  /// In en, this message translates to:
  /// **'Business Dinner'**
  String get businessDinner;

  /// No description provided for @dateNight.
  ///
  /// In en, this message translates to:
  /// **'Date Night'**
  String get dateNight;

  /// No description provided for @familyGathering.
  ///
  /// In en, this message translates to:
  /// **'Family Gathering'**
  String get familyGathering;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// No description provided for @seating.
  ///
  /// In en, this message translates to:
  /// **'Seating'**
  String get seating;

  /// No description provided for @occasion.
  ///
  /// In en, this message translates to:
  /// **'Occasion'**
  String get occasion;

  /// No description provided for @allergiesSpecialNeeds.
  ///
  /// In en, this message translates to:
  /// **'Allergies, special needs... (optional)'**
  String get allergiesSpecialNeeds;

  /// No description provided for @freeCancellationRestaurant.
  ///
  /// In en, this message translates to:
  /// **'Free cancellation up to 2 hours before your reservation'**
  String get freeCancellationRestaurant;

  /// No description provided for @continueToPreferences.
  ///
  /// In en, this message translates to:
  /// **'Continue to Preferences'**
  String get continueToPreferences;

  /// No description provided for @confirmReservation.
  ///
  /// In en, this message translates to:
  /// **'Confirm Reservation'**
  String get confirmReservation;

  /// No description provided for @selectADate.
  ///
  /// In en, this message translates to:
  /// **'Select a date'**
  String get selectADate;

  /// No description provided for @bookingConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Booking Confirmed!'**
  String get bookingConfirmed;

  /// No description provided for @reservationConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Reservation Confirmed!'**
  String get reservationConfirmed;

  /// No description provided for @hotelRoomAllSet.
  ///
  /// In en, this message translates to:
  /// **'Your hotel room is all set. Check your email for details.'**
  String get hotelRoomAllSet;

  /// No description provided for @tableReservedReminder.
  ///
  /// In en, this message translates to:
  /// **'Your table is reserved. We\'ll send a reminder before your visit.'**
  String get tableReservedReminder;

  /// No description provided for @reservationId.
  ///
  /// In en, this message translates to:
  /// **'Reservation ID'**
  String get reservationId;

  /// No description provided for @referenceCopied.
  ///
  /// In en, this message translates to:
  /// **'Reference copied!'**
  String get referenceCopied;

  /// No description provided for @saveNumberRecords.
  ///
  /// In en, this message translates to:
  /// **'Save this number for your records'**
  String get saveNumberRecords;

  /// No description provided for @viewMyBookings.
  ///
  /// In en, this message translates to:
  /// **'View My Bookings'**
  String get viewMyBookings;

  /// No description provided for @viewMyReservations.
  ///
  /// In en, this message translates to:
  /// **'View My Reservations'**
  String get viewMyReservations;

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get backToHome;

  /// No description provided for @payment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get payment;

  /// No description provided for @secure.
  ///
  /// In en, this message translates to:
  /// **'Secure'**
  String get secure;

  /// No description provided for @cardDetails.
  ///
  /// In en, this message translates to:
  /// **'Card Details'**
  String get cardDetails;

  /// No description provided for @cardNumber.
  ///
  /// In en, this message translates to:
  /// **'Card Number'**
  String get cardNumber;

  /// No description provided for @cardHolderName.
  ///
  /// In en, this message translates to:
  /// **'Card Holder Name'**
  String get cardHolderName;

  /// No description provided for @saveCardForFuture.
  ///
  /// In en, this message translates to:
  /// **'Save card for future payments'**
  String get saveCardForFuture;

  /// No description provided for @cardEncryptedSecure.
  ///
  /// In en, this message translates to:
  /// **'Your card is encrypted and secure'**
  String get cardEncryptedSecure;

  /// No description provided for @redirectedToPayment.
  ///
  /// In en, this message translates to:
  /// **'You will be redirected to {method} to complete your payment.'**
  String redirectedToPayment(Object method);

  /// No description provided for @paymentSecurityNote.
  ///
  /// In en, this message translates to:
  /// **'Your payment is secured with 256-bit SSL encryption. We never store your card details.'**
  String get paymentSecurityNote;

  /// No description provided for @payWithAmount.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount}'**
  String payWithAmount(Object amount);

  /// No description provided for @paymentSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Payment Successful!'**
  String get paymentSuccessful;

  /// No description provided for @transactionIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Transaction ID: {id}'**
  String transactionIdLabel(Object id);

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @orderSummary.
  ///
  /// In en, this message translates to:
  /// **'Order Summary'**
  String get orderSummary;

  /// No description provided for @totalAmount.
  ///
  /// In en, this message translates to:
  /// **'Total Amount'**
  String get totalAmount;

  /// No description provided for @enterCardNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter card number'**
  String get enterCardNumber;

  /// No description provided for @enterCompleteCardNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter complete card number'**
  String get enterCompleteCardNumber;

  /// No description provided for @enterCardHolderName.
  ///
  /// In en, this message translates to:
  /// **'Enter card holder name'**
  String get enterCardHolderName;

  /// No description provided for @paidFor.
  ///
  /// In en, this message translates to:
  /// **'{amount} paid for\n{place}'**
  String paidFor(Object amount, Object place);

  /// No description provided for @creditCard.
  ///
  /// In en, this message translates to:
  /// **'Credit Card'**
  String get creditCard;

  /// No description provided for @debitCard.
  ///
  /// In en, this message translates to:
  /// **'Debit Card'**
  String get debitCard;

  /// No description provided for @roomsLabel.
  ///
  /// In en, this message translates to:
  /// **'Rooms'**
  String get roomsLabel;

  /// No description provided for @nightsCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Nights'**
  String get nightsCountLabel;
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
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
