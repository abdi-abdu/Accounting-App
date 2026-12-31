import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_am.dart';
import 'app_localizations_en.dart';
import 'app_localizations_om.dart';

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
    Locale('am'),
    Locale('en'),
    Locale('om')
  ];

  /// The application title
  ///
  /// In en, this message translates to:
  /// **'SBA App'**
  String get appTitle;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInTitle;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @signInButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInButton;

  /// No description provided for @signOutTooltip.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOutTooltip;

  /// No description provided for @backButtonTooltip.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get backButtonTooltip;

  /// No description provided for @setupVerifiedTitle.
  ///
  /// In en, this message translates to:
  /// **'Setup verified'**
  String get setupVerifiedTitle;

  /// Shown on the home screen after login
  ///
  /// In en, this message translates to:
  /// **'Signed in as {name}'**
  String signedInAs(String name);

  /// No description provided for @roleLabel.
  ///
  /// In en, this message translates to:
  /// **'Role: {role}'**
  String roleLabel(String role);

  /// No description provided for @businessIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Business ID: {id}'**
  String businessIdLabel(String id);

  /// No description provided for @noProfileFound.
  ///
  /// In en, this message translates to:
  /// **'No profile found for this user.'**
  String get noProfileFound;

  /// No description provided for @errorLoadingProfile.
  ///
  /// In en, this message translates to:
  /// **'Error loading profile: {error}'**
  String errorLoadingProfile(String error);

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageAmharic.
  ///
  /// In en, this message translates to:
  /// **'አማርኛ'**
  String get languageAmharic;

  /// No description provided for @languageOromo.
  ///
  /// In en, this message translates to:
  /// **'Afaan Oromoo'**
  String get languageOromo;

  /// No description provided for @currencySymbol.
  ///
  /// In en, this message translates to:
  /// **'Birr'**
  String get currencySymbol;

  /// No description provided for @currencyCode.
  ///
  /// In en, this message translates to:
  /// **'ETB'**
  String get currencyCode;

  /// No description provided for @signUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get signUpTitle;

  /// No description provided for @signUpButton.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get signUpButton;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get alreadyHaveAccount;

  /// No description provided for @noAccountYet.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? Sign up'**
  String get noAccountYet;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPasswordLabel;

  /// No description provided for @passwordsDontMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords don\'t match'**
  String get passwordsDontMatch;

  /// No description provided for @checkEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get checkEmailTitle;

  /// No description provided for @checkEmailBody.
  ///
  /// In en, this message translates to:
  /// **'We sent a confirmation link to {email}. Click it, then come back and sign in.'**
  String checkEmailBody(String email);

  /// No description provided for @businessSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up your business'**
  String get businessSetupTitle;

  /// No description provided for @businessNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Business name'**
  String get businessNameLabel;

  /// No description provided for @fullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Your full name'**
  String get fullNameLabel;

  /// No description provided for @completeSetupButton.
  ///
  /// In en, this message translates to:
  /// **'Complete setup'**
  String get completeSetupButton;

  /// No description provided for @setupFailed.
  ///
  /// In en, this message translates to:
  /// **'Setup failed: {error}'**
  String setupFailed(String error);

  /// No description provided for @categoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesTitle;

  /// No description provided for @categoriesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No categories yet. Tap + to add one.'**
  String get categoriesEmpty;

  /// No description provided for @categoryAddButton.
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get categoryAddButton;

  /// No description provided for @categoryAddTitle.
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get categoryAddTitle;

  /// No description provided for @categoryNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Category name'**
  String get categoryNameLabel;

  /// No description provided for @categoryNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Beverages'**
  String get categoryNameHint;

  /// No description provided for @categoryRenameTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename category'**
  String get categoryRenameTitle;

  /// No description provided for @categorySaveButton.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get categorySaveButton;

  /// No description provided for @categoryCancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get categoryCancelButton;

  /// No description provided for @categoryDeactivateTitle.
  ///
  /// In en, this message translates to:
  /// **'Deactivate category'**
  String get categoryDeactivateTitle;

  /// No description provided for @categoryDeactivateConfirm.
  ///
  /// In en, this message translates to:
  /// **'Deactivate \"{name}\"? Items in this category will not be deleted.'**
  String categoryDeactivateConfirm(Object name);

  /// No description provided for @categoryDeactivateConfirmWithCount.
  ///
  /// In en, this message translates to:
  /// **'Deactivate \"{name}\"? This category contains {count} active item(s). They will not be deleted.'**
  String categoryDeactivateConfirmWithCount(String name, int count);

  /// No description provided for @categoryDeactivateButton.
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get categoryDeactivateButton;

  /// No description provided for @categoryErrorEmpty.
  ///
  /// In en, this message translates to:
  /// **'Name cannot be empty.'**
  String get categoryErrorEmpty;

  /// No description provided for @categoryErrorTooLong.
  ///
  /// In en, this message translates to:
  /// **'Name is too long (max 60 characters).'**
  String get categoryErrorTooLong;

  /// No description provided for @categoryErrorDuplicate.
  ///
  /// In en, this message translates to:
  /// **'A category named \"{name}\" already exists.'**
  String categoryErrorDuplicate(String name);

  /// No description provided for @categoryShowInactive.
  ///
  /// In en, this message translates to:
  /// **'Show inactive'**
  String get categoryShowInactive;

  /// No description provided for @categoryInactiveLabel.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get categoryInactiveLabel;

  /// Section heading for active categories
  ///
  /// In en, this message translates to:
  /// **'Active categories ({count})'**
  String categoriesActiveHeading(int count);

  /// Section heading for inactive categories
  ///
  /// In en, this message translates to:
  /// **'Inactive categories ({count})'**
  String categoriesInactiveHeading(int count);

  /// No description provided for @categoriesNoInactive.
  ///
  /// In en, this message translates to:
  /// **'No inactive categories'**
  String get categoriesNoInactive;

  /// No description provided for @categoryReactivateTitle.
  ///
  /// In en, this message translates to:
  /// **'Reactivate category'**
  String get categoryReactivateTitle;

  /// No description provided for @categoryReactivateConflict.
  ///
  /// In en, this message translates to:
  /// **'Cannot reactivate \"{name}\": a category named \"{existingName}\" is already active.'**
  String categoryReactivateConflict(String name, String existingName);

  /// No description provided for @categoriesNavLabel.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesNavLabel;

  /// No description provided for @itemsTitle.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get itemsTitle;

  /// No description provided for @itemsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No items yet. Tap + to add one.'**
  String get itemsEmpty;

  /// No description provided for @itemAddButton.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get itemAddButton;

  /// No description provided for @itemAddTitle.
  ///
  /// In en, this message translates to:
  /// **'New item'**
  String get itemAddTitle;

  /// No description provided for @itemEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit item'**
  String get itemEditTitle;

  /// No description provided for @itemNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Item name'**
  String get itemNameLabel;

  /// No description provided for @itemNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Coca-Cola 300ml'**
  String get itemNameHint;

  /// No description provided for @itemCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get itemCategoryLabel;

  /// No description provided for @itemCategoryHint.
  ///
  /// In en, this message translates to:
  /// **'Select a category'**
  String get itemCategoryHint;

  /// No description provided for @itemNoCategoriesMessage.
  ///
  /// In en, this message translates to:
  /// **'No categories available'**
  String get itemNoCategoriesMessage;

  /// No description provided for @itemNoCategoriesHint.
  ///
  /// In en, this message translates to:
  /// **'Please create a category first before adding items.'**
  String get itemNoCategoriesHint;

  /// No description provided for @itemCategoriesLoadError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load categories.'**
  String get itemCategoriesLoadError;

  /// No description provided for @itemCategoryInactiveLabel.
  ///
  /// In en, this message translates to:
  /// **'(inactive)'**
  String get itemCategoryInactiveLabel;

  /// No description provided for @itemCategoryInactiveCanMove.
  ///
  /// In en, this message translates to:
  /// **'This item\'s category is inactive. You can move it to an active category.'**
  String get itemCategoryInactiveCanMove;

  /// No description provided for @itemCreateCategoryButton.
  ///
  /// In en, this message translates to:
  /// **'Create category'**
  String get itemCreateCategoryButton;

  /// No description provided for @itemUnitOfMeasureLabel.
  ///
  /// In en, this message translates to:
  /// **'Unit of measure'**
  String get itemUnitOfMeasureLabel;

  /// No description provided for @itemUnitOfMeasureHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. piece, kg, liter'**
  String get itemUnitOfMeasureHint;

  /// No description provided for @itemUnitOtherOption.
  ///
  /// In en, this message translates to:
  /// **'Other (custom)'**
  String get itemUnitOtherOption;

  /// No description provided for @itemUnitCustomLabel.
  ///
  /// In en, this message translates to:
  /// **'Custom unit'**
  String get itemUnitCustomLabel;

  /// No description provided for @itemUnitCustomHint.
  ///
  /// In en, this message translates to:
  /// **'Enter custom unit'**
  String get itemUnitCustomHint;

  /// No description provided for @itemUnitPiece.
  ///
  /// In en, this message translates to:
  /// **'Piece'**
  String get itemUnitPiece;

  /// No description provided for @itemUnitKg.
  ///
  /// In en, this message translates to:
  /// **'Kilogram'**
  String get itemUnitKg;

  /// No description provided for @itemUnitGram.
  ///
  /// In en, this message translates to:
  /// **'Gram'**
  String get itemUnitGram;

  /// No description provided for @itemUnitLiter.
  ///
  /// In en, this message translates to:
  /// **'Liter'**
  String get itemUnitLiter;

  /// No description provided for @itemUnitMl.
  ///
  /// In en, this message translates to:
  /// **'Milliliter'**
  String get itemUnitMl;

  /// No description provided for @itemUnitMeter.
  ///
  /// In en, this message translates to:
  /// **'Meter'**
  String get itemUnitMeter;

  /// No description provided for @itemUnitCm.
  ///
  /// In en, this message translates to:
  /// **'Centimeter'**
  String get itemUnitCm;

  /// No description provided for @itemUnitBox.
  ///
  /// In en, this message translates to:
  /// **'Box'**
  String get itemUnitBox;

  /// No description provided for @itemUnitPack.
  ///
  /// In en, this message translates to:
  /// **'Pack'**
  String get itemUnitPack;

  /// No description provided for @itemUnitBag.
  ///
  /// In en, this message translates to:
  /// **'Bag'**
  String get itemUnitBag;

  /// No description provided for @itemUnitBottle.
  ///
  /// In en, this message translates to:
  /// **'Bottle'**
  String get itemUnitBottle;

  /// No description provided for @itemUnitDozen.
  ///
  /// In en, this message translates to:
  /// **'Dozen'**
  String get itemUnitDozen;

  /// No description provided for @itemSellingPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Selling price ({currency})'**
  String itemSellingPriceLabel(String currency);

  /// No description provided for @itemSellingPriceHint.
  ///
  /// In en, this message translates to:
  /// **'0.00'**
  String get itemSellingPriceHint;

  /// No description provided for @itemReorderThresholdLabel.
  ///
  /// In en, this message translates to:
  /// **'Reorder threshold'**
  String get itemReorderThresholdLabel;

  /// No description provided for @itemReorderThresholdHint.
  ///
  /// In en, this message translates to:
  /// **'0'**
  String get itemReorderThresholdHint;

  /// No description provided for @itemBarcodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Barcode (optional)'**
  String get itemBarcodeLabel;

  /// No description provided for @itemBarcodeHint.
  ///
  /// In en, this message translates to:
  /// **'Enter barcode'**
  String get itemBarcodeHint;

  /// No description provided for @itemSaveButton.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get itemSaveButton;

  /// No description provided for @itemCancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get itemCancelButton;

  /// No description provided for @itemDeactivateTitle.
  ///
  /// In en, this message translates to:
  /// **'Deactivate item'**
  String get itemDeactivateTitle;

  /// No description provided for @itemDeactivateConfirm.
  ///
  /// In en, this message translates to:
  /// **'Deactivate \"{name}\"? This will hide it from new sales but keep historical data.'**
  String itemDeactivateConfirm(String name);

  /// No description provided for @itemDeactivateButton.
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get itemDeactivateButton;

  /// No description provided for @itemErrorNameEmpty.
  ///
  /// In en, this message translates to:
  /// **'Name cannot be empty.'**
  String get itemErrorNameEmpty;

  /// No description provided for @itemErrorNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Name is too long (max 100 characters).'**
  String get itemErrorNameTooLong;

  /// No description provided for @itemErrorCategoryNotSelected.
  ///
  /// In en, this message translates to:
  /// **'Please select a category.'**
  String get itemErrorCategoryNotSelected;

  /// No description provided for @itemErrorCategoryMustBeActive.
  ///
  /// In en, this message translates to:
  /// **'Please select an active category.'**
  String get itemErrorCategoryMustBeActive;

  /// No description provided for @itemErrorUnitEmpty.
  ///
  /// In en, this message translates to:
  /// **'Unit of measure cannot be empty.'**
  String get itemErrorUnitEmpty;

  /// No description provided for @itemErrorPriceInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid price.'**
  String get itemErrorPriceInvalid;

  /// No description provided for @itemErrorPriceNegative.
  ///
  /// In en, this message translates to:
  /// **'Price cannot be negative.'**
  String get itemErrorPriceNegative;

  /// No description provided for @itemErrorPriceZero.
  ///
  /// In en, this message translates to:
  /// **'Price must be greater than zero.'**
  String get itemErrorPriceZero;

  /// No description provided for @itemErrorThresholdInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid threshold.'**
  String get itemErrorThresholdInvalid;

  /// No description provided for @itemErrorThresholdNegative.
  ///
  /// In en, this message translates to:
  /// **'Threshold cannot be negative.'**
  String get itemErrorThresholdNegative;

  /// No description provided for @itemErrorThresholdFractional.
  ///
  /// In en, this message translates to:
  /// **'This unit does not allow fractional quantities. Please enter a whole number.'**
  String get itemErrorThresholdFractional;

  /// No description provided for @itemsNavLabel.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get itemsNavLabel;

  /// No description provided for @itemsLoadingMessage.
  ///
  /// In en, this message translates to:
  /// **'Loading items...'**
  String get itemsLoadingMessage;

  /// No description provided for @itemsErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Failed to load items'**
  String get itemsErrorMessage;

  /// No description provided for @itemsEmptyOwner.
  ///
  /// In en, this message translates to:
  /// **'No items yet'**
  String get itemsEmptyOwner;

  /// No description provided for @itemsEmptyOwnerMessage.
  ///
  /// In en, this message translates to:
  /// **'Tap the + button below to add your first item'**
  String get itemsEmptyOwnerMessage;

  /// No description provided for @itemsEmptyStaff.
  ///
  /// In en, this message translates to:
  /// **'No items yet'**
  String get itemsEmptyStaff;

  /// No description provided for @itemsEmptyStaffMessage.
  ///
  /// In en, this message translates to:
  /// **'Items will appear here once they are added'**
  String get itemsEmptyStaffMessage;

  /// No description provided for @itemShowInactive.
  ///
  /// In en, this message translates to:
  /// **'Show inactive'**
  String get itemShowInactive;

  /// No description provided for @itemInactiveLabel.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get itemInactiveLabel;

  /// No description provided for @itemReactivateTitle.
  ///
  /// In en, this message translates to:
  /// **'Reactivate item'**
  String get itemReactivateTitle;

  /// No description provided for @itemReactivateNameConflict.
  ///
  /// In en, this message translates to:
  /// **'Cannot reactivate \"{name}\": an item named \"{existingName}\" is already active.'**
  String itemReactivateNameConflict(String name, String existingName);

  /// No description provided for @itemDeactivateFormButton.
  ///
  /// In en, this message translates to:
  /// **'Deactivate item'**
  String get itemDeactivateFormButton;

  /// No description provided for @itemDeactivateFormConfirm.
  ///
  /// In en, this message translates to:
  /// **'Deactivate \"{name}\"? It will no longer appear in lists or be available for selling or stock entry. Historical data is kept.'**
  String itemDeactivateFormConfirm(String name);

  /// No description provided for @formCloseTooltip.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get formCloseTooltip;

  /// No description provided for @itemsRetryButton.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get itemsRetryButton;

  /// No description provided for @itemNoCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'No category'**
  String get itemNoCategoryLabel;

  /// No description provided for @itemsActiveHeading.
  ///
  /// In en, this message translates to:
  /// **'Active items ({count})'**
  String itemsActiveHeading(int count);

  /// No description provided for @itemsInactiveHeading.
  ///
  /// In en, this message translates to:
  /// **'Inactive items ({count})'**
  String itemsInactiveHeading(int count);

  /// No description provided for @itemsNoInactiveNote.
  ///
  /// In en, this message translates to:
  /// **'No inactive items'**
  String get itemsNoInactiveNote;

  /// No description provided for @itemPhotoSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get itemPhotoSectionTitle;

  /// No description provided for @itemPhotoAddButton.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get itemPhotoAddButton;

  /// No description provided for @itemPhotoSourceCamera.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get itemPhotoSourceCamera;

  /// No description provided for @itemPhotoSourceGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get itemPhotoSourceGallery;

  /// No description provided for @itemPhotoChangeButton.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get itemPhotoChangeButton;

  /// No description provided for @itemPhotoRemoveButton.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get itemPhotoRemoveButton;

  /// No description provided for @itemPhotoRemoveConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get itemPhotoRemoveConfirmTitle;

  /// No description provided for @itemPhotoRemoveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to remove this photo? This action cannot be undone.'**
  String get itemPhotoRemoveConfirm;

  /// No description provided for @itemPhotoPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'No photo'**
  String get itemPhotoPlaceholder;

  /// No description provided for @itemPhotoProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing image...'**
  String get itemPhotoProcessing;

  /// No description provided for @itemPhotoUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading photo...'**
  String get itemPhotoUploading;

  /// No description provided for @itemPhotoSuccess.
  ///
  /// In en, this message translates to:
  /// **'Photo updated successfully'**
  String get itemPhotoSuccess;

  /// No description provided for @itemPhotoError.
  ///
  /// In en, this message translates to:
  /// **'Photo operation failed'**
  String get itemPhotoError;

  /// No description provided for @itemPhotoUploadButton.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get itemPhotoUploadButton;

  /// No description provided for @itemPhotoCancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get itemPhotoCancelButton;

  /// No description provided for @itemPhotoErrorProcessing.
  ///
  /// In en, this message translates to:
  /// **'Could not process image. Please try a different photo.'**
  String get itemPhotoErrorProcessing;

  /// No description provided for @itemPhotoUploadError.
  ///
  /// In en, this message translates to:
  /// **'Photo upload failed. Please check your connection and try again.'**
  String get itemPhotoUploadError;

  /// No description provided for @itemPhotoSizeWarning.
  ///
  /// In en, this message translates to:
  /// **'Large images will be resized to 512px.'**
  String get itemPhotoSizeWarning;

  /// No description provided for @itemPhotoIneligibleDirty.
  ///
  /// In en, this message translates to:
  /// **'Cannot update photo: item has pending changes. Please wait for synchronization to complete.'**
  String get itemPhotoIneligibleDirty;

  /// No description provided for @itemPhotoIneligibleMissing.
  ///
  /// In en, this message translates to:
  /// **'Cannot update photo: item not found. Please refresh and try again.'**
  String get itemPhotoIneligibleMissing;

  /// No description provided for @stockTitle.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get stockTitle;

  /// No description provided for @stockEmpty.
  ///
  /// In en, this message translates to:
  /// **'No items yet. Add items first to manage stock.'**
  String get stockEmpty;

  /// No description provided for @stockAddButton.
  ///
  /// In en, this message translates to:
  /// **'Add stock'**
  String get stockAddButton;

  /// No description provided for @stockBatchesButton.
  ///
  /// In en, this message translates to:
  /// **'Batches'**
  String get stockBatchesButton;

  /// No description provided for @stockAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add stock'**
  String get stockAddTitle;

  /// No description provided for @stockQuantityLabel.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get stockQuantityLabel;

  /// No description provided for @stockQuantityHint.
  ///
  /// In en, this message translates to:
  /// **'0'**
  String get stockQuantityHint;

  /// No description provided for @stockCostPerUnitLabel.
  ///
  /// In en, this message translates to:
  /// **'Cost per unit ({currency})'**
  String stockCostPerUnitLabel(String currency);

  /// No description provided for @stockCostPerUnitHint.
  ///
  /// In en, this message translates to:
  /// **'0.00'**
  String get stockCostPerUnitHint;

  /// No description provided for @stockTotalCostLabel.
  ///
  /// In en, this message translates to:
  /// **'Total cost: {amount}'**
  String stockTotalCostLabel(String amount);

  /// No description provided for @stockSaveButton.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get stockSaveButton;

  /// No description provided for @stockCancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get stockCancelButton;

  /// No description provided for @stockBatchesTitle.
  ///
  /// In en, this message translates to:
  /// **'Stock batches'**
  String get stockBatchesTitle;

  /// No description provided for @stockBatchesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No batches yet.'**
  String get stockBatchesEmpty;

  /// No description provided for @stockBatchReceivedLabel.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get stockBatchReceivedLabel;

  /// No description provided for @stockBatchRemainingLabel.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get stockBatchRemainingLabel;

  /// No description provided for @stockBatchCostLabel.
  ///
  /// In en, this message translates to:
  /// **'Cost per unit'**
  String get stockBatchCostLabel;

  /// No description provided for @stockBatchStatusUntouched.
  ///
  /// In en, this message translates to:
  /// **'Untouched'**
  String get stockBatchStatusUntouched;

  /// No description provided for @stockBatchStatusPartiallySold.
  ///
  /// In en, this message translates to:
  /// **'Partly sold'**
  String get stockBatchStatusPartiallySold;

  /// No description provided for @stockBatchStatusVoided.
  ///
  /// In en, this message translates to:
  /// **'Voided'**
  String get stockBatchStatusVoided;

  /// No description provided for @stockVoidButton.
  ///
  /// In en, this message translates to:
  /// **'Void'**
  String get stockVoidButton;

  /// No description provided for @stockVoidTitle.
  ///
  /// In en, this message translates to:
  /// **'Void batch'**
  String get stockVoidTitle;

  /// No description provided for @stockVoidConfirm.
  ///
  /// In en, this message translates to:
  /// **'Void this batch? This cannot be undone.'**
  String get stockVoidConfirm;

  /// No description provided for @stockVoidSuccess.
  ///
  /// In en, this message translates to:
  /// **'Batch voided successfully.'**
  String get stockVoidSuccess;

  /// No description provided for @stockVoidErrorAlreadyVoided.
  ///
  /// In en, this message translates to:
  /// **'This batch is already voided.'**
  String get stockVoidErrorAlreadyVoided;

  /// No description provided for @stockVoidErrorPartiallyConsumed.
  ///
  /// In en, this message translates to:
  /// **'Cannot void a batch that has been partially consumed.'**
  String get stockVoidErrorPartiallyConsumed;

  /// No description provided for @stockStatusOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get stockStatusOutOfStock;

  /// No description provided for @stockStatusLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get stockStatusLow;

  /// No description provided for @stockStatusOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get stockStatusOk;

  /// No description provided for @stockErrorQuantityInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid quantity.'**
  String get stockErrorQuantityInvalid;

  /// No description provided for @stockErrorQuantityZero.
  ///
  /// In en, this message translates to:
  /// **'Quantity must be greater than zero.'**
  String get stockErrorQuantityZero;

  /// No description provided for @stockErrorQuantityFractional.
  ///
  /// In en, this message translates to:
  /// **'Fractional quantities not allowed for this unit.'**
  String get stockErrorQuantityFractional;

  /// No description provided for @stockErrorCostInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid cost.'**
  String get stockErrorCostInvalid;

  /// No description provided for @stockErrorCostZero.
  ///
  /// In en, this message translates to:
  /// **'Cost per unit must be greater than zero.'**
  String get stockErrorCostZero;

  /// No description provided for @stockErrorItemNotFound.
  ///
  /// In en, this message translates to:
  /// **'Item not found.'**
  String get stockErrorItemNotFound;

  /// No description provided for @stockErrorItemInactive.
  ///
  /// In en, this message translates to:
  /// **'Cannot add stock to an inactive item.'**
  String get stockErrorItemInactive;

  /// No description provided for @stockAddSuccess.
  ///
  /// In en, this message translates to:
  /// **'Stock added successfully.'**
  String get stockAddSuccess;

  /// No description provided for @stockNavLabel.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get stockNavLabel;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navItems.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get navItems;

  /// No description provided for @navStock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get navStock;

  /// No description provided for @navMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get navMore;

  /// No description provided for @offlineBannerMessage.
  ///
  /// In en, this message translates to:
  /// **'Changes are saved on this device and will sync when back online'**
  String get offlineBannerMessage;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @emptyStateNoData.
  ///
  /// In en, this message translates to:
  /// **'No data yet'**
  String get emptyStateNoData;

  /// No description provided for @errorViewMessage.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorViewMessage;

  /// No description provided for @loadingMessage.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loadingMessage;

  /// Greeting on the home screen
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String homeGreeting(String name);

  /// No description provided for @homeRoleOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get homeRoleOwner;

  /// No description provided for @homeRoleStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get homeRoleStaff;

  /// No description provided for @homeQuickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get homeQuickActions;

  /// No description provided for @authErrorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Invalid email or password. Please check and try again.'**
  String get authErrorInvalidCredentials;

  /// No description provided for @authErrorEmailNotConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your email address before signing in. Check your inbox for the confirmation link.'**
  String get authErrorEmailNotConfirmed;

  /// No description provided for @authErrorUserAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'An account with this email already exists. Try signing in instead.'**
  String get authErrorUserAlreadyExists;

  /// No description provided for @authErrorWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Password is too weak. Please use at least 6 characters.'**
  String get authErrorWeakPassword;

  /// No description provided for @authErrorRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait a moment and try again.'**
  String get authErrorRateLimited;

  /// No description provided for @authErrorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network error. Please check your internet connection and try again.'**
  String get authErrorNetwork;

  /// No description provided for @authErrorUnknown.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred. Please try again.'**
  String get authErrorUnknown;

  /// No description provided for @authErrorEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email is required.'**
  String get authErrorEmailRequired;

  /// No description provided for @authErrorEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address.'**
  String get authErrorEmailInvalid;

  /// No description provided for @authErrorPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters.'**
  String get authErrorPasswordTooShort;

  /// No description provided for @authErrorBusinessNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Business name is required.'**
  String get authErrorBusinessNameRequired;

  /// No description provided for @authErrorFullNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Full name is required.'**
  String get authErrorFullNameRequired;

  /// No description provided for @passwordVisibilityShow.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get passwordVisibilityShow;

  /// No description provided for @passwordVisibilityHide.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get passwordVisibilityHide;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordButton.
  ///
  /// In en, this message translates to:
  /// **'Send Reset Link'**
  String get forgotPasswordButton;

  /// No description provided for @forgotPasswordEmailSent.
  ///
  /// In en, this message translates to:
  /// **'If an account exists with this email, you will receive a password reset link shortly.'**
  String get forgotPasswordEmailSent;

  /// No description provided for @forgotPasswordBackToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to Sign In'**
  String get forgotPasswordBackToLogin;

  /// No description provided for @resetPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Set New Password'**
  String get resetPasswordTitle;

  /// No description provided for @resetPasswordNewPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get resetPasswordNewPasswordLabel;

  /// No description provided for @resetPasswordConfirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm New Password'**
  String get resetPasswordConfirmPasswordLabel;

  /// No description provided for @resetPasswordSubmitButton.
  ///
  /// In en, this message translates to:
  /// **'Update Password'**
  String get resetPasswordSubmitButton;

  /// No description provided for @resetPasswordSuccess.
  ///
  /// In en, this message translates to:
  /// **'Password updated successfully. You can now sign in with your new password.'**
  String get resetPasswordSuccess;

  /// No description provided for @resetPasswordExpiredSession.
  ///
  /// In en, this message translates to:
  /// **'This reset link has expired or is invalid. Please request a new one.'**
  String get resetPasswordExpiredSession;

  /// No description provided for @resetPasswordBackToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to Sign In'**
  String get resetPasswordBackToLogin;

  /// No description provided for @resetPasswordRequestNew.
  ///
  /// In en, this message translates to:
  /// **'Request New Link'**
  String get resetPasswordRequestNew;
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
      <String>['am', 'en', 'om'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'am':
      return AppLocalizationsAm();
    case 'en':
      return AppLocalizationsEn();
    case 'om':
      return AppLocalizationsOm();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
