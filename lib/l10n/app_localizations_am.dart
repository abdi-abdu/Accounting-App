// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Amharic (`am`).
class AppLocalizationsAm extends AppLocalizations {
  AppLocalizationsAm([String locale = 'am']) : super(locale);

  @override
  String get appTitle => 'SBA መተግበሪያ';

  @override
  String get signInTitle => 'ግባ';

  @override
  String get emailLabel => 'ኢሜይል';

  @override
  String get passwordLabel => 'የይለፍ ቃል';

  @override
  String get signInButton => 'ግባ';

  @override
  String get signOutTooltip => 'ውጣ';

  @override
  String get backButtonTooltip => 'ተመለስ';

  @override
  String get setupVerifiedTitle => 'ማዋቀር ተረጋግጧል';

  @override
  String signedInAs(String name) {
    return 'እንደ $name ገብተዋል';
  }

  @override
  String roleLabel(String role) {
    return 'ሚና: $role';
  }

  @override
  String businessIdLabel(String id) {
    return 'የንግድ መታወቂያ: $id';
  }

  @override
  String get noProfileFound => 'ለዚህ ተጠቃሚ መገለጫ አልተገኘም።';

  @override
  String errorLoadingProfile(String error) {
    return 'መገለጫን በመጫን ላይ ስህተት: $error';
  }

  @override
  String get languageLabel => 'ቋንቋ';

  @override
  String get languageEnglish => 'እንግሊዝኛ';

  @override
  String get languageAmharic => 'አማርኛ';

  @override
  String get languageOromo => 'አፋን ኦሮሞ';

  @override
  String get currencySymbol => 'ብር';

  @override
  String get currencyCode => 'ETB';

  @override
  String get signUpTitle => 'መለያ ይፍጠሩ';

  @override
  String get signUpButton => 'ተመዝገብ';

  @override
  String get alreadyHaveAccount => 'መለያ አለዎት? ይግቡ';

  @override
  String get noAccountYet => 'መለያ የለዎትም? ይመዝገቡ';

  @override
  String get confirmPasswordLabel => 'የይለፍ ቃል ያረጋግጡ';

  @override
  String get passwordsDontMatch => 'የይለፍ ቃላት አይዛመዱም';

  @override
  String get checkEmailTitle => 'ኢሜይልዎን ያረጋግጡ';

  @override
  String checkEmailBody(String email) {
    return 'ወደ $email የማረጋገጫ ማገናኛ ልከናል። ይጫኑት፣ ከዚያም ተመልሰው ይግቡ።';
  }

  @override
  String get businessSetupTitle => 'ንግድዎን ያዋቅሩ';

  @override
  String get businessNameLabel => 'የንግድ ስም';

  @override
  String get fullNameLabel => 'ሙሉ ስምዎ';

  @override
  String get completeSetupButton => 'ማዋቀሩን ጨርስ';

  @override
  String setupFailed(String error) {
    return 'ማዋቀር አልተሳካም: $error';
  }

  @override
  String get categoriesTitle => 'ምድቦች';

  @override
  String get categoriesEmpty => 'እስካሁን ምድቦች የሉም። ለማከል + ይጫኑ።';

  @override
  String get categoryAddButton => 'ምድብ አክል';

  @override
  String get categoryAddTitle => 'አዲስ ምድብ';

  @override
  String get categoryNameLabel => 'የምድብ ስም';

  @override
  String get categoryNameHint => 'ለምሳሌ፦ መጠጦች';

  @override
  String get categoryRenameTitle => 'ምድብ ስም ቀይር';

  @override
  String get categorySaveButton => 'አስቀምጥ';

  @override
  String get categoryCancelButton => 'ሰርዝ';

  @override
  String get categoryDeactivateTitle => 'ምድቡን አቦዝን';

  @override
  String categoryDeactivateConfirm(Object name) {
    return '\"$name\" ን ማቦዘን ይፈልጋሉ? ዕቃዎቹ አይሰረዙም።';
  }

  @override
  String categoryDeactivateConfirmWithCount(String name, int count) {
    return '\"$name\" ን ማቦዘን ይፈልጋሉ? ይህ ምድብ $count ንቁ እቃዎችን ይዟል። አይሰረዙም።';
  }

  @override
  String get categoryDeactivateButton => 'አቦዝን';

  @override
  String get categoryErrorEmpty => 'ስሙ ባዶ ሊሆን አይችልም።';

  @override
  String get categoryErrorTooLong => 'ስሙ ረጅም ነው (ከፍተኛ 60 ፊደሎች)።';

  @override
  String categoryErrorDuplicate(String name) {
    return '\"$name\" ብሎ የሚጠራ ምድብ አስቀድሞ አለ።';
  }

  @override
  String get categoryShowInactive => 'የተቦዘኑ አሳይ';

  @override
  String get categoryInactiveLabel => 'የተቦዘነ';

  @override
  String categoriesActiveHeading(int count) {
    return 'ንቁ ምድቦች ($count)';
  }

  @override
  String categoriesInactiveHeading(int count) {
    return 'የተቦዘኑ ምድቦች ($count)';
  }

  @override
  String get categoriesNoInactive => 'የተቦዘኑ ምድቦች የሉም';

  @override
  String get categoryReactivateTitle => 'ምድብን አንቀሳቅስ';

  @override
  String categoryReactivateConflict(String name, String existingName) {
    return '\"$name\"ን ማንቀሳቀስ አይቻልም፦ \"$existingName\" የሚባል ምድብ አስቀድሞ ንቁ ነው።';
  }

  @override
  String get categoriesNavLabel => 'ምድቦች';

  @override
  String get itemsTitle => 'እቃዎች';

  @override
  String get itemsEmpty => 'እስካሁን እቃዎች የሉም። ለማከል + ይጫኑ።';

  @override
  String get itemAddButton => 'እቃ አክል';

  @override
  String get itemAddTitle => 'አዲስ እቃ';

  @override
  String get itemEditTitle => 'እቃ አርትዕ';

  @override
  String get itemNameLabel => 'የእቃ ስም';

  @override
  String get itemNameHint => 'ለምሳሌ፦ ኮካ-ኮላ 300ሚሊ';

  @override
  String get itemCategoryLabel => 'ምድብ';

  @override
  String get itemCategoryHint => 'ምድብ ይምረጡ';

  @override
  String get itemNoCategoriesMessage => 'ምንም ምድቦች የሉም';

  @override
  String get itemNoCategoriesHint => 'እባክዎ እቃዎችን ከመጨመር በፊት ቀድሞ ምድብ ይፍጠሩ።';

  @override
  String get itemCategoriesLoadError => 'ምድቦችን መጫን አልተሳካም።';

  @override
  String get itemCategoryInactiveLabel => '(የተቦዘነ)';

  @override
  String get itemCategoryInactiveCanMove =>
      'የዚህ እቃ ምድብ የተቦዘነ ነው። ወደ ንቁ ምድብ ማዛወር ይችላሉ።';

  @override
  String get itemCreateCategoryButton => 'ምድብ ፍጠር';

  @override
  String get itemUnitOfMeasureLabel => 'የመለኪያ ክፍል';

  @override
  String get itemUnitOfMeasureHint => 'ለምሳሌ፦ ቁራጭ፣ ኪሎ፣ ሊትር';

  @override
  String get itemUnitOtherOption => 'ሌላ (ብጁ)';

  @override
  String get itemUnitCustomLabel => 'ብጁ መለኪያ';

  @override
  String get itemUnitCustomHint => 'ብጁ መለኪያ ያስገቡ';

  @override
  String get itemUnitPiece => 'ቁራጭ';

  @override
  String get itemUnitKg => 'ኪሎግራም';

  @override
  String get itemUnitGram => 'ግራም';

  @override
  String get itemUnitLiter => 'ሊትር';

  @override
  String get itemUnitMl => 'ሚሊሊትር';

  @override
  String get itemUnitMeter => 'ሜትር';

  @override
  String get itemUnitCm => 'ሴንቲሜትር';

  @override
  String get itemUnitBox => 'ሳጥን';

  @override
  String get itemUnitPack => 'ፓኬት';

  @override
  String get itemUnitBag => 'ከረጢት';

  @override
  String get itemUnitBottle => 'ጠርሙስ';

  @override
  String get itemUnitDozen => 'ደርዘን';

  @override
  String itemSellingPriceLabel(String currency) {
    return 'የሽያጭ ዋጋ ($currency)';
  }

  @override
  String get itemSellingPriceHint => '0.00';

  @override
  String get itemReorderThresholdLabel => 'የድጋሚ ትዕዛዝ ወሰን';

  @override
  String get itemReorderThresholdHint => '0';

  @override
  String get itemBarcodeLabel => 'ባርኮድ (አማራጭ)';

  @override
  String get itemBarcodeHint => 'ባርኮድ ያስገቡ';

  @override
  String get itemSaveButton => 'አስቀምጥ';

  @override
  String get itemCancelButton => 'ሰርዝ';

  @override
  String get itemDeactivateTitle => 'እቃውን አቦዝን';

  @override
  String itemDeactivateConfirm(String name) {
    return '\"$name\" ን ማቦዘን ይፈልጋሉ? ይህ ከአዳዲስ ሽያጮች ያድገዋል ነገር ግን የታሪክ መረጃን ያስቀምጣል።';
  }

  @override
  String get itemDeactivateButton => 'አቦዝን';

  @override
  String get itemErrorNameEmpty => 'ስሙ ባዶ ሊሆን አይችልም።';

  @override
  String get itemErrorNameTooLong => 'ስሙ ረጅም ነው (ከፍተኛ 100 ፊደሎች)።';

  @override
  String get itemErrorCategoryNotSelected => 'እባክዎ ምድብ ይምረጡ።';

  @override
  String get itemErrorCategoryMustBeActive => 'እባክዎ ንቁ ምድብ ይምረጡ።';

  @override
  String get itemErrorUnitEmpty => 'የመለኪያ ክፍል ባዶ ሊሆን አይችልም።';

  @override
  String get itemErrorPriceInvalid => 'እባክዎ ትክክለኛ ዋጋ ያስገቡ።';

  @override
  String get itemErrorPriceNegative => 'ዋጋ አሉታዊ ሊሆን አይችልም።';

  @override
  String get itemErrorPriceZero => 'ዋጋ ከዜሮ በላይ መሆን አለበት።';

  @override
  String get itemErrorThresholdInvalid => 'እባክዎ ትክክለኛ ወሰን ያስገቡ።';

  @override
  String get itemErrorThresholdNegative => 'ወሰን አሉታዊ ሊሆን አይችልም።';

  @override
  String get itemErrorThresholdFractional =>
      'ይህ መለኪያ ክፍል ክፍልፋይ መጠኖችን አይፈቅድም። እባክዎ ሙሉ ቁጥር ያስገቡ።';

  @override
  String get itemsNavLabel => 'እቃዎች';

  @override
  String get itemsLoadingMessage => 'እቃዎች በመጫን ላይ...';

  @override
  String get itemsErrorMessage => 'እቃዎችን መጫን አልተሳካም';

  @override
  String get itemsEmptyOwner => 'እስካሁን እቃዎች የሉም';

  @override
  String get itemsEmptyOwnerMessage => 'የመጀመሪያውን እቃዎን ለመጨመር ከታች + ቁልፍን ይንኩ';

  @override
  String get itemsEmptyStaff => 'እስካሁን እቃዎች የሉም';

  @override
  String get itemsEmptyStaffMessage => 'እቃዎች ሲጨመሩ እዚህ ይታያሉ';

  @override
  String get itemShowInactive => 'የተቦዘኑ አሳይ';

  @override
  String get itemInactiveLabel => 'የተቦዘነ';

  @override
  String get itemReactivateTitle => 'እቃውን አንቀሳቅስ';

  @override
  String itemReactivateNameConflict(String name, String existingName) {
    return '\"$name\"ን ማንቀሳቀስ አይቻልም፦ \"$existingName\" የሚባል እቃ አስቀድሞ ንቁ ነው።';
  }

  @override
  String get itemDeactivateFormButton => 'እቃውን አቦዝን';

  @override
  String itemDeactivateFormConfirm(String name) {
    return '\"$name\"ን ማቦዘን ይፈልጋሉ? ከዚህ ጀምሮ ዝርዝሮች ውስጥ አይታይም እና ለሽያጭ ወይም ለክምችት ማስገቢያ አይገኝም። የታሪክ መረጃ ተይዟል።';
  }

  @override
  String get formCloseTooltip => 'ዝጋ';

  @override
  String get itemsRetryButton => 'እንደገና ሞክር';

  @override
  String get itemNoCategoryLabel => 'ምድብ የለም';

  @override
  String itemsActiveHeading(int count) {
    return 'ንቁ እቃዎች ($count)';
  }

  @override
  String itemsInactiveHeading(int count) {
    return 'የተቦዘኑ እቃዎች ($count)';
  }

  @override
  String get itemsNoInactiveNote => 'የተቦዘኑ እቃዎች የሉም';

  @override
  String get itemPhotoSectionTitle => 'ፎቶ';

  @override
  String get itemPhotoAddButton => 'ፎቶ ያክሉ';

  @override
  String get itemPhotoSourceCamera => 'ፎቶ ያንሱ';

  @override
  String get itemPhotoSourceGallery => 'ከማጠራቀሚያ ይምረጡ';

  @override
  String get itemPhotoChangeButton => 'ፎቶ ይቀይሩ';

  @override
  String get itemPhotoRemoveButton => 'ያስወግዱ';

  @override
  String get itemPhotoRemoveConfirmTitle => 'ፎቶ ያስወግዱ';

  @override
  String get itemPhotoRemoveConfirm =>
      'ይህን ፎቶ ማስወገድ ፈልገዋል? ይህ ተግባር መልሰው ማምጣት አይቻልም።';

  @override
  String get itemPhotoPlaceholder => 'ፎቶ የለም';

  @override
  String get itemPhotoProcessing => 'ምስል በማቀናበር ላይ...';

  @override
  String get itemPhotoUploading => 'ፎቶ እየተላከ ነው...';

  @override
  String get itemPhotoSuccess => 'ፎቶ በተሳካ ሁኔታ ተዘምኗል';

  @override
  String get itemPhotoError => 'የፎቶ ስራ አልተሳካም';

  @override
  String get itemPhotoUploadButton => 'ስቀል';

  @override
  String get itemPhotoCancelButton => 'ሰርዝ';

  @override
  String get itemPhotoErrorProcessing => 'ምስሉን ማቀናበር አልተቻለም። እባክዎ ሌላ ፎቶ ይሞክሩ።';

  @override
  String get itemPhotoUploadError =>
      'ፎቶ መላክ አልተሳካም። እባክዎ ግንኙነትዎን ያረጋግጡና እንደገና ይሞክሩ።';

  @override
  String get itemPhotoSizeWarning => 'ትልልቅ ምስሎች ወደ 512px ይለወጣሉ።';

  @override
  String get itemPhotoIneligibleDirty =>
      'ፎቶ ማዘመን አይቻልም፤ እቃው ለውጦች እየተጠባበቀ ነው። እባክዎ ማመሳሰል እስኪጠናቀቅ ይጠብቁ።';

  @override
  String get itemPhotoIneligibleMissing =>
      'ፎቶ ማዘመን አይቻልም፤ እቃው አልተገኘም። እባክዎ አድስ ያድርጉና እንደገና ይሞክሩ።';

  @override
  String get stockTitle => 'ክምችት';

  @override
  String get stockEmpty => 'እስካሁን እቃዎች የሉም። በመጀመሪያ እቃዎችን ያክሉ።';

  @override
  String get stockAddButton => 'ክምችት አክል';

  @override
  String get stockBatchesButton => 'ተከታታዮች';

  @override
  String get stockAddTitle => 'ክምችት አክል';

  @override
  String get stockQuantityLabel => 'መጠን';

  @override
  String get stockQuantityHint => '0';

  @override
  String stockCostPerUnitLabel(String currency) {
    return 'ለአንድ ክፍል ዋጋ ($currency)';
  }

  @override
  String get stockCostPerUnitHint => '0.00';

  @override
  String stockTotalCostLabel(String amount) {
    return 'ጠቅላላ ወጪ፦ $amount';
  }

  @override
  String get stockSaveButton => 'አስቀምጥ';

  @override
  String get stockCancelButton => 'ሰርዝ';

  @override
  String get stockBatchesTitle => 'የክምችት ተከታታዮች';

  @override
  String get stockBatchesEmpty => 'እስካሁን ተከታታዮች የሉም።';

  @override
  String get stockBatchReceivedLabel => 'ተቀብሏል';

  @override
  String get stockBatchRemainingLabel => 'የቀረው';

  @override
  String get stockBatchCostLabel => 'ለአንድ ክፍል ዋጋ';

  @override
  String get stockBatchStatusUntouched => 'ያልተነካ';

  @override
  String get stockBatchStatusPartiallySold => 'በከፊል ተሽጧል';

  @override
  String get stockBatchStatusVoided => 'ተሰርዟል';

  @override
  String get stockVoidButton => 'ሰርዝ';

  @override
  String get stockVoidTitle => 'ተከታታይ ሰርዝ';

  @override
  String get stockVoidConfirm => 'ይህን ተከታታይ መሰረዝ ይፈልጋሉ? ይህ መመለስ አይችልም።';

  @override
  String get stockVoidSuccess => 'ተከታታዩ በተሳካ ሁኔታ ተሰርዟል።';

  @override
  String get stockVoidErrorAlreadyVoided => 'ይህ ተከታታይ አስቀድሞ ተሰርዟል።';

  @override
  String get stockVoidErrorPartiallyConsumed =>
      'በከፊል የተጠቀመበት ተከታታይ መሰረዝ አይቻልም።';

  @override
  String get stockStatusOutOfStock => 'ክምችት አለቀ';

  @override
  String get stockStatusLow => 'ዝቅተኛ';

  @override
  String get stockStatusOk => 'ጥሩ';

  @override
  String get stockErrorQuantityInvalid => 'እባክዎ ትክክለኛ መጠን ያስገቡ።';

  @override
  String get stockErrorQuantityZero => 'መጠን ከዜሮ የበለጠ መሆን አለበት።';

  @override
  String get stockErrorQuantityFractional => 'ለዚህ መለኪያ ክፍልፋይ መጠኖች አይፈቀዱም።';

  @override
  String get stockErrorCostInvalid => 'እባክዎ ትክክለኛ ዋጋ ያስገቡ።';

  @override
  String get stockErrorCostZero => 'ለአንድ ክፍል ዋጋ ከዜሮ የበለጠ መሆን አለበት።';

  @override
  String get stockErrorItemNotFound => 'እቃው አልተገኘም።';

  @override
  String get stockErrorItemInactive => 'ወደ የተቦዘነ እቃ ክምችት መጨመር አይቻልም።';

  @override
  String get stockAddSuccess => 'ክምችት በተሳካ ሁኔታ ታክሏል።';

  @override
  String get stockNavLabel => 'ክምችት';

  @override
  String get navHome => 'መነሻ';

  @override
  String get navItems => 'ዕቃዎች';

  @override
  String get navStock => 'አቅርቦት';

  @override
  String get navMore => 'ተጨማሪ';

  @override
  String get offlineBannerMessage =>
      'ለውጦች በዚህ መሣሪያ ላይ ተቀምጠዋል እና በመስመር ላይ ሲመለሱ ይመሳሰላሉ';

  @override
  String get settingsLanguage => 'ቋንቋ';

  @override
  String get signOut => 'ውጣ';

  @override
  String get cancel => 'ሰርዝ';

  @override
  String get retry => 'እንደገና ሞክር';

  @override
  String get emptyStateNoData => 'ገና ምንም መረጃ የለም';

  @override
  String get errorViewMessage => 'የሆነ ስህተት ተፈጥሯል';

  @override
  String get loadingMessage => 'በመጫን ላይ...';

  @override
  String homeGreeting(String name) {
    return 'ሰላም፣ $name';
  }

  @override
  String get homeRoleOwner => 'ባለቤት';

  @override
  String get homeRoleStaff => 'ሰራተኛ';

  @override
  String get homeQuickActions => 'ፈጣን እርምጃዎች';

  @override
  String get authErrorInvalidCredentials =>
      'ልክ ያልሆነ ኢሜይል ወይም የይለፍ ቃል። እባክዎ ያረጋግጡ እና እንደገና ይሞክሩ።';

  @override
  String get authErrorEmailNotConfirmed =>
      'ከመግባትዎ በፊት እባክዎ የኢሜይል አድራሻዎን ያረጋግጡ። የማረጋገጫውን ማገናኛ ለማግኘት የመልእክት ሳጥንዎን ይመልከቱ።';

  @override
  String get authErrorUserAlreadyExists =>
      'በዚህ ኢሜይል መለያ አስቀድሞ አለ። በምትኩ መግባትን ይሞክሩ።';

  @override
  String get authErrorWeakPassword =>
      'የይለፍ ቃሉ በጣም ደካማ ነው። እባክዎ ቢያንስ 6 ፊደሎችን ይጠቀሙ።';

  @override
  String get authErrorRateLimited => 'ብዙ ሙከራዎች። እባክዎ ትንሽ ይጠብቁ እና እንደገና ይሞክሩ።';

  @override
  String get authErrorNetwork =>
      'የኔትወርክ ስህተት። እባክዎ የበይነመረብ ግንኙነትዎን ያረጋግጡ እና እንደገና ይሞክሩ።';

  @override
  String get authErrorUnknown => 'ያልተጠበቀ ስህተት ተፈጥሯል። እባክዎ እንደገና ይሞክሩ።';

  @override
  String get authErrorEmailRequired => 'ኢሜይል ያስፈልጋል።';

  @override
  String get authErrorEmailInvalid => 'እባክዎ ትክክለኛ የኢሜይል አድራሻ ያስገቡ።';

  @override
  String get authErrorPasswordTooShort => 'የይለፍ ቃል ቢያንስ 6 ፊደሎች መሆን አለበት።';

  @override
  String get authErrorBusinessNameRequired => 'የንግድ ስም ያስፈልጋል።';

  @override
  String get authErrorFullNameRequired => 'ሙሉ ስም ያስፈልጋል።';

  @override
  String get passwordVisibilityShow => 'የይለፍ ቃል አሳይ';

  @override
  String get passwordVisibilityHide => 'የይለፍ ቃል ደብቅ';

  @override
  String get forgotPasswordTitle => 'የይለፍ ቃል ረሱ';

  @override
  String get forgotPasswordButton => 'የማስጀመሪያ አገናኝ ላክ';

  @override
  String get forgotPasswordEmailSent =>
      'በዚህ ኢሜል መለያ ካለ፣ የይለፍ ቃል ዳግም ማስጀመሪያ አገናኝ በቅርቡ ይደርስዎታል።';

  @override
  String get forgotPasswordBackToLogin => 'ወደ መግቢያ ተመለስ';

  @override
  String get resetPasswordTitle => 'አዲስ የይለፍ ቃል ያስገቡ';

  @override
  String get resetPasswordNewPasswordLabel => 'አዲስ የይለፍ ቃል';

  @override
  String get resetPasswordConfirmPasswordLabel => 'የይለፍ ቃል ያረጋግጡ';

  @override
  String get resetPasswordSubmitButton => 'የይለፍ ቃል አዘምን';

  @override
  String get resetPasswordSuccess =>
      'የይለፍ ቃሉ በተሳካ ሁኔታ ተዘምኗል። አሁን በአዲሱ የይለፍ ቃልዎ መግባት ይችላሉ።';

  @override
  String get resetPasswordExpiredSession =>
      'ይህ የማስጀመሪያ አገናኝ ጊዜው አልፎበታል ወይም ልክ ያልሆነ ነው። እባክዎ አዲስ ይጠይቁ።';

  @override
  String get resetPasswordBackToLogin => 'ወደ መግቢያ ተመለስ';

  @override
  String get resetPasswordRequestNew => 'አዲስ አገናኝ ይጠይቁ';
}
