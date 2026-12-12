// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'SBA App';

  @override
  String get signInTitle => 'Sign in';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get signInButton => 'Sign in';

  @override
  String get signOutTooltip => 'Sign out';

  @override
  String get backButtonTooltip => 'Back';

  @override
  String get setupVerifiedTitle => 'Setup verified';

  @override
  String signedInAs(String name) {
    return 'Signed in as $name';
  }

  @override
  String roleLabel(String role) {
    return 'Role: $role';
  }

  @override
  String businessIdLabel(String id) {
    return 'Business ID: $id';
  }

  @override
  String get noProfileFound => 'No profile found for this user.';

  @override
  String errorLoadingProfile(String error) {
    return 'Error loading profile: $error';
  }

  @override
  String get languageLabel => 'Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageAmharic => 'አማርኛ';

  @override
  String get languageOromo => 'Afaan Oromoo';

  @override
  String get currencySymbol => 'Birr';

  @override
  String get currencyCode => 'ETB';

  @override
  String get signUpTitle => 'Create your account';

  @override
  String get signUpButton => 'Sign up';

  @override
  String get alreadyHaveAccount => 'Already have an account? Sign in';

  @override
  String get noAccountYet => 'Don\'t have an account? Sign up';

  @override
  String get confirmPasswordLabel => 'Confirm password';

  @override
  String get passwordsDontMatch => 'Passwords don\'t match';

  @override
  String get checkEmailTitle => 'Check your email';

  @override
  String checkEmailBody(String email) {
    return 'We sent a confirmation link to $email. Click it, then come back and sign in.';
  }

  @override
  String get businessSetupTitle => 'Set up your business';

  @override
  String get businessNameLabel => 'Business name';

  @override
  String get fullNameLabel => 'Your full name';

  @override
  String get completeSetupButton => 'Complete setup';

  @override
  String setupFailed(String error) {
    return 'Setup failed: $error';
  }

  @override
  String get categoriesTitle => 'Categories';

  @override
  String get categoriesEmpty => 'No categories yet. Tap + to add one.';

  @override
  String get categoryAddButton => 'Add category';

  @override
  String get categoryAddTitle => 'New category';

  @override
  String get categoryNameLabel => 'Category name';

  @override
  String get categoryNameHint => 'e.g. Beverages';

  @override
  String get categoryRenameTitle => 'Rename category';

  @override
  String get categorySaveButton => 'Save';

  @override
  String get categoryCancelButton => 'Cancel';

  @override
  String get categoryDeactivateTitle => 'Deactivate category';

  @override
  String categoryDeactivateConfirm(Object name) {
    return 'Deactivate \"$name\"? Items in this category will not be deleted.';
  }

  @override
  String categoryDeactivateConfirmWithCount(String name, int count) {
    return 'Deactivate \"$name\"? This category contains $count active item(s). They will not be deleted.';
  }

  @override
  String get categoryDeactivateButton => 'Deactivate';

  @override
  String get categoryErrorEmpty => 'Name cannot be empty.';

  @override
  String get categoryErrorTooLong => 'Name is too long (max 60 characters).';

  @override
  String categoryErrorDuplicate(String name) {
    return 'A category named \"$name\" already exists.';
  }

  @override
  String get categoryShowInactive => 'Show inactive';

  @override
  String get categoryInactiveLabel => 'Inactive';

  @override
  String get categoryReactivateTitle => 'Reactivate category';

  @override
  String categoryReactivateConflict(String name, String existingName) {
    return 'Cannot reactivate \"$name\": a category named \"$existingName\" is already active.';
  }

  @override
  String get categoriesNavLabel => 'Categories';

  @override
  String get itemsTitle => 'Items';

  @override
  String get itemsEmpty => 'No items yet. Tap + to add one.';

  @override
  String get itemAddButton => 'Add item';

  @override
  String get itemAddTitle => 'New item';

  @override
  String get itemEditTitle => 'Edit item';

  @override
  String get itemNameLabel => 'Item name';

  @override
  String get itemNameHint => 'e.g. Coca-Cola 300ml';

  @override
  String get itemCategoryLabel => 'Category';

  @override
  String get itemCategoryHint => 'Select a category';

  @override
  String get itemNoCategoriesMessage => 'No categories available';

  @override
  String get itemNoCategoriesHint =>
      'Please create a category first before adding items.';

  @override
  String get itemCategoriesLoadError => 'Failed to load categories.';

  @override
  String get itemCategoryInactiveLabel => '(inactive)';

  @override
  String get itemCategoryInactiveCanMove =>
      'This item\'s category is inactive. You can move it to an active category.';

  @override
  String get itemCreateCategoryButton => 'Create category';

  @override
  String get itemUnitOfMeasureLabel => 'Unit of measure';

  @override
  String get itemUnitOfMeasureHint => 'e.g. piece, kg, liter';

  @override
  String get itemUnitOtherOption => 'Other (custom)';

  @override
  String get itemUnitCustomLabel => 'Custom unit';

  @override
  String get itemUnitCustomHint => 'Enter custom unit';

  @override
  String get itemUnitPiece => 'Piece';

  @override
  String get itemUnitKg => 'Kilogram';

  @override
  String get itemUnitGram => 'Gram';

  @override
  String get itemUnitLiter => 'Liter';

  @override
  String get itemUnitMl => 'Milliliter';

  @override
  String get itemUnitMeter => 'Meter';

  @override
  String get itemUnitCm => 'Centimeter';

  @override
  String get itemUnitBox => 'Box';

  @override
  String get itemUnitPack => 'Pack';

  @override
  String get itemUnitBag => 'Bag';

  @override
  String get itemUnitBottle => 'Bottle';

  @override
  String get itemUnitDozen => 'Dozen';

  @override
  String itemSellingPriceLabel(String currency) {
    return 'Selling price ($currency)';
  }

  @override
  String get itemSellingPriceHint => '0.00';

  @override
  String get itemReorderThresholdLabel => 'Reorder threshold';

  @override
  String get itemReorderThresholdHint => '0';

  @override
  String get itemBarcodeLabel => 'Barcode (optional)';

  @override
  String get itemBarcodeHint => 'Enter barcode';

  @override
  String get itemSaveButton => 'Save';

  @override
  String get itemCancelButton => 'Cancel';

  @override
  String get itemDeactivateTitle => 'Deactivate item';

  @override
  String itemDeactivateConfirm(String name) {
    return 'Deactivate \"$name\"? This will hide it from new sales but keep historical data.';
  }

  @override
  String get itemDeactivateButton => 'Deactivate';

  @override
  String get itemErrorNameEmpty => 'Name cannot be empty.';

  @override
  String get itemErrorNameTooLong => 'Name is too long (max 100 characters).';

  @override
  String get itemErrorCategoryNotSelected => 'Please select a category.';

  @override
  String get itemErrorCategoryMustBeActive =>
      'Please select an active category.';

  @override
  String get itemErrorUnitEmpty => 'Unit of measure cannot be empty.';

  @override
  String get itemErrorPriceInvalid => 'Please enter a valid price.';

  @override
  String get itemErrorPriceNegative => 'Price cannot be negative.';

  @override
  String get itemErrorThresholdInvalid => 'Please enter a valid threshold.';

  @override
  String get itemErrorThresholdNegative => 'Threshold cannot be negative.';

  @override
  String get itemErrorThresholdFractional =>
      'This unit does not allow fractional quantities. Please enter a whole number.';

  @override
  String get itemsNavLabel => 'Items';
}
