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
  String categoriesActiveHeading(int count) {
    return 'Active categories ($count)';
  }

  @override
  String categoriesInactiveHeading(int count) {
    return 'Inactive categories ($count)';
  }

  @override
  String get categoriesNoInactive => 'No inactive categories';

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
  String get itemErrorPriceZero => 'Price must be greater than zero.';

  @override
  String get itemErrorThresholdInvalid => 'Please enter a valid threshold.';

  @override
  String get itemErrorThresholdNegative => 'Threshold cannot be negative.';

  @override
  String get itemErrorThresholdFractional =>
      'This unit does not allow fractional quantities. Please enter a whole number.';

  @override
  String get itemsNavLabel => 'Items';

  @override
  String get itemsLoadingMessage => 'Loading items...';

  @override
  String get itemsErrorMessage => 'Failed to load items';

  @override
  String get itemsEmptyOwner => 'No items yet';

  @override
  String get itemsEmptyOwnerMessage =>
      'Tap the + button below to add your first item';

  @override
  String get itemsEmptyStaff => 'No items yet';

  @override
  String get itemsEmptyStaffMessage =>
      'Items will appear here once they are added';

  @override
  String get itemShowInactive => 'Show inactive';

  @override
  String get itemInactiveLabel => 'Inactive';

  @override
  String get itemReactivateTitle => 'Reactivate item';

  @override
  String itemReactivateNameConflict(String name, String existingName) {
    return 'Cannot reactivate \"$name\": an item named \"$existingName\" is already active.';
  }

  @override
  String get itemDeactivateFormButton => 'Deactivate item';

  @override
  String itemDeactivateFormConfirm(String name) {
    return 'Deactivate \"$name\"? It will no longer appear in lists or be available for selling or stock entry. Historical data is kept.';
  }

  @override
  String get formCloseTooltip => 'Close';

  @override
  String get itemsRetryButton => 'Retry';

  @override
  String get itemNoCategoryLabel => 'No category';

  @override
  String itemsActiveHeading(int count) {
    return 'Active items ($count)';
  }

  @override
  String itemsInactiveHeading(int count) {
    return 'Inactive items ($count)';
  }

  @override
  String get itemsNoInactiveNote => 'No inactive items';

  @override
  String get itemPhotoSectionTitle => 'Photo';

  @override
  String get itemPhotoAddButton => 'Add photo';

  @override
  String get itemPhotoSourceCamera => 'Take photo';

  @override
  String get itemPhotoSourceGallery => 'Choose from gallery';

  @override
  String get itemPhotoChangeButton => 'Change photo';

  @override
  String get itemPhotoRemoveButton => 'Remove';

  @override
  String get itemPhotoRemoveConfirmTitle => 'Remove photo';

  @override
  String get itemPhotoRemoveConfirm =>
      'Are you sure you want to remove this photo? This action cannot be undone.';

  @override
  String get itemPhotoPlaceholder => 'No photo';

  @override
  String get itemPhotoProcessing => 'Processing image...';

  @override
  String get itemPhotoUploading => 'Uploading photo...';

  @override
  String get itemPhotoSuccess => 'Photo updated successfully';

  @override
  String get itemPhotoError => 'Photo operation failed';

  @override
  String get itemPhotoUploadButton => 'Upload';

  @override
  String get itemPhotoCancelButton => 'Cancel';

  @override
  String get itemPhotoErrorProcessing =>
      'Could not process image. Please try a different photo.';

  @override
  String get itemPhotoUploadError =>
      'Photo upload failed. Please check your connection and try again.';

  @override
  String get itemPhotoSizeWarning => 'Large images will be resized to 512px.';

  @override
  String get itemPhotoIneligibleDirty =>
      'Cannot update photo: item has pending changes. Please wait for synchronization to complete.';

  @override
  String get itemPhotoIneligibleMissing =>
      'Cannot update photo: item not found. Please refresh and try again.';

  @override
  String get stockTitle => 'Stock';

  @override
  String get stockEmpty => 'No items yet. Add items first to manage stock.';

  @override
  String get stockAddButton => 'Add stock';

  @override
  String get stockBatchesButton => 'Batches';

  @override
  String get stockAddTitle => 'Add stock';

  @override
  String get stockQuantityLabel => 'Quantity';

  @override
  String get stockQuantityHint => '0';

  @override
  String stockCostPerUnitLabel(String currency) {
    return 'Cost per unit ($currency)';
  }

  @override
  String get stockCostPerUnitHint => '0.00';

  @override
  String stockTotalCostLabel(String amount) {
    return 'Total cost: $amount';
  }

  @override
  String get stockSaveButton => 'Save';

  @override
  String get stockCancelButton => 'Cancel';

  @override
  String get stockBatchesTitle => 'Stock batches';

  @override
  String get stockBatchesEmpty => 'No batches yet.';

  @override
  String get stockBatchReceivedLabel => 'Received';

  @override
  String get stockBatchRemainingLabel => 'Remaining';

  @override
  String get stockBatchCostLabel => 'Cost per unit';

  @override
  String get stockBatchStatusUntouched => 'Untouched';

  @override
  String get stockBatchStatusPartiallySold => 'Partly sold';

  @override
  String get stockBatchStatusVoided => 'Voided';

  @override
  String get stockVoidButton => 'Void';

  @override
  String get stockVoidTitle => 'Void batch';

  @override
  String get stockVoidConfirm => 'Void this batch? This cannot be undone.';

  @override
  String get stockVoidSuccess => 'Batch voided successfully.';

  @override
  String get stockVoidErrorAlreadyVoided => 'This batch is already voided.';

  @override
  String get stockVoidErrorPartiallyConsumed =>
      'Cannot void a batch that has been partially consumed.';

  @override
  String get stockStatusOutOfStock => 'Out of stock';

  @override
  String get stockStatusLow => 'Low';

  @override
  String get stockStatusOk => 'OK';

  @override
  String get stockErrorQuantityInvalid => 'Please enter a valid quantity.';

  @override
  String get stockErrorQuantityZero => 'Quantity must be greater than zero.';

  @override
  String get stockErrorQuantityFractional =>
      'Fractional quantities not allowed for this unit.';

  @override
  String get stockErrorCostInvalid => 'Please enter a valid cost.';

  @override
  String get stockErrorCostZero => 'Cost per unit must be greater than zero.';

  @override
  String get stockErrorItemNotFound => 'Item not found.';

  @override
  String get stockErrorItemInactive => 'Cannot add stock to an inactive item.';

  @override
  String get stockAddSuccess => 'Stock added successfully.';

  @override
  String get stockNavLabel => 'Stock';

  @override
  String get navHome => 'Home';

  @override
  String get navItems => 'Items';

  @override
  String get navStock => 'Stock';

  @override
  String get navMore => 'More';

  @override
  String get offlineBannerMessage =>
      'Changes are saved on this device and will sync when back online';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get signOut => 'Sign out';

  @override
  String get cancel => 'Cancel';

  @override
  String get retry => 'Retry';

  @override
  String get emptyStateNoData => 'No data yet';

  @override
  String get errorViewMessage => 'Something went wrong';

  @override
  String get loadingMessage => 'Loading...';

  @override
  String homeGreeting(String name) {
    return 'Hello, $name';
  }

  @override
  String get homeRoleOwner => 'Owner';

  @override
  String get homeRoleStaff => 'Staff';

  @override
  String get homeQuickActions => 'Quick actions';

  @override
  String get authErrorInvalidCredentials =>
      'Invalid email or password. Please check and try again.';

  @override
  String get authErrorEmailNotConfirmed =>
      'Please confirm your email address before signing in. Check your inbox for the confirmation link.';

  @override
  String get authErrorUserAlreadyExists =>
      'An account with this email already exists. Try signing in instead.';

  @override
  String get authErrorWeakPassword =>
      'Password is too weak. Please use at least 6 characters.';

  @override
  String get authErrorRateLimited =>
      'Too many attempts. Please wait a moment and try again.';

  @override
  String get authErrorNetwork =>
      'Network error. Please check your internet connection and try again.';

  @override
  String get authErrorUnknown =>
      'An unexpected error occurred. Please try again.';

  @override
  String get authErrorEmailRequired => 'Email is required.';

  @override
  String get authErrorEmailInvalid => 'Please enter a valid email address.';

  @override
  String get authErrorPasswordTooShort =>
      'Password must be at least 6 characters.';

  @override
  String get authErrorBusinessNameRequired => 'Business name is required.';

  @override
  String get authErrorFullNameRequired => 'Full name is required.';

  @override
  String get passwordVisibilityShow => 'Show password';

  @override
  String get passwordVisibilityHide => 'Hide password';

  @override
  String get forgotPasswordTitle => 'Forgot Password';

  @override
  String get forgotPasswordButton => 'Send Reset Link';

  @override
  String get forgotPasswordEmailSent =>
      'If an account exists with this email, you will receive a password reset link shortly.';

  @override
  String get forgotPasswordBackToLogin => 'Back to Sign In';

  @override
  String get resetPasswordTitle => 'Set New Password';

  @override
  String get resetPasswordNewPasswordLabel => 'New Password';

  @override
  String get resetPasswordConfirmPasswordLabel => 'Confirm New Password';

  @override
  String get resetPasswordSubmitButton => 'Update Password';

  @override
  String get resetPasswordSuccess =>
      'Password updated successfully. You can now sign in with your new password.';

  @override
  String get resetPasswordExpiredSession =>
      'This reset link has expired or is invalid. Please request a new one.';

  @override
  String get resetPasswordBackToLogin => 'Back to Sign In';

  @override
  String get resetPasswordRequestNew => 'Request New Link';
}
