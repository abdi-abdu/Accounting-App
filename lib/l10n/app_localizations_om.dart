// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Oromo (`om`).
class AppLocalizationsOm extends AppLocalizations {
  AppLocalizationsOm([String locale = 'om']) : super(locale);

  @override
  String get appTitle => 'Appilikeeshinii SBA';

  @override
  String get signInTitle => 'Seenuu';

  @override
  String get emailLabel => 'Imeelii';

  @override
  String get passwordLabel => 'Jecha Iccitii';

  @override
  String get signInButton => 'Seenuu';

  @override
  String get signOutTooltip => 'Ba\'uu';

  @override
  String get backButtonTooltip => 'Deebi\'uu';

  @override
  String get setupVerifiedTitle => 'Qindaa\'inni Mirkanaa\'eera';

  @override
  String signedInAs(String name) {
    return 'Akka $name seentaniirtu';
  }

  @override
  String roleLabel(String role) {
    return 'Gahee: $role';
  }

  @override
  String businessIdLabel(String id) {
    return 'Eenyummaa Daldalaa: $id';
  }

  @override
  String get noProfileFound => 'Fayyadamaa kanaaf ibsi hin argamne.';

  @override
  String errorLoadingProfile(String error) {
    return 'Dogoggora ibsa fe\'uu keessatti: $error';
  }

  @override
  String get languageLabel => 'Afaan';

  @override
  String get languageEnglish => 'Ingiliffa';

  @override
  String get languageAmharic => 'Amaariffa';

  @override
  String get languageOromo => 'Afaan Oromoo';

  @override
  String get currencySymbol => 'Birrii';

  @override
  String get currencyCode => 'ETB';

  @override
  String get signUpTitle => 'Akkaawuntii uumi';

  @override
  String get signUpButton => 'Galmaa\'i';

  @override
  String get alreadyHaveAccount => 'Duraan akkaawuntii qabdaa? Seenuu';

  @override
  String get noAccountYet => 'Akkaawuntii hin qabdu? Galmaa\'i';

  @override
  String get confirmPasswordLabel => 'Jecha iccitii mirkaneessi';

  @override
  String get passwordsDontMatch => 'Jechi iccitii wal hin simne';

  @override
  String get checkEmailTitle => 'Imeelii kee ilaali';

  @override
  String checkEmailBody(String email) {
    return 'Hidhannoo mirkaneessaa gara $email erginee jirra. Tuqi, ergasii deebi\'ii seeni.';
  }

  @override
  String get businessSetupTitle => 'Daldala kee qindeessi';

  @override
  String get businessNameLabel => 'Maqaa Daldalaa';

  @override
  String get fullNameLabel => 'Maqaa kee guutuu';

  @override
  String get completeSetupButton => 'Qindaa\'ina xumuri';

  @override
  String setupFailed(String error) {
    return 'Qindaa\'inni hin milkoofne: $error';
  }

  @override
  String get categoriesTitle => 'Kutaalee';

  @override
  String get categoriesEmpty =>
      'Hanga ammaa kutaaleen hin jiran. + tuqii itti dabaluu.';

  @override
  String get categoryAddButton => 'Kutaa dabaluu';

  @override
  String get categoryAddTitle => 'Kutaa haaraa';

  @override
  String get categoryNameLabel => 'Maqaa kutaa';

  @override
  String get categoryNameHint => 'Fkn: Dhugaatii';

  @override
  String get categoryRenameTitle => 'Maqaa kutaa jijjiiri';

  @override
  String get categorySaveButton => 'Kuusi';

  @override
  String get categoryCancelButton => 'Dhiisi';

  @override
  String get categoryDeactivateTitle => 'Kutaa dhaabi';

  @override
  String categoryDeactivateConfirm(Object name) {
    return '\"$name\" dhaabuu barbaaddaa? Meeshaaleen hin haqu\'aman.';
  }

  @override
  String categoryDeactivateConfirmWithCount(String name, int count) {
    return '\"$name\" dhaabuu barbaaddaa? Kutaan kun meeshaalee $count of danda\'aa qaba. Hin haqu\'aman.';
  }

  @override
  String get categoryDeactivateButton => 'Dhaabi';

  @override
  String get categoryErrorEmpty => 'Maqaan duwwaa ta\'uu hin danda\'u.';

  @override
  String get categoryErrorTooLong => 'Maqaan dheeraadha (hamma 60 qubee).';

  @override
  String categoryErrorDuplicate(String name) {
    return 'Kutaan \"$name\" jedhu duraan jira.';
  }

  @override
  String get categoryShowInactive => 'Dhaabbatanii agarsiisi';

  @override
  String get categoryInactiveLabel => 'Dhaabbate';

  @override
  String categoriesActiveHeading(int count) {
    return 'Kutaalee socho\'aa ($count)';
  }

  @override
  String categoriesInactiveHeading(int count) {
    return 'Kutaalee dhaabbatanii ($count)';
  }

  @override
  String get categoriesNoInactive => 'Kutaalee dhaabbatanii hin jiran';

  @override
  String get categoryReactivateTitle => 'Kutaa deebi\'ee ka\'umsi';

  @override
  String categoryReactivateConflict(String name, String existingName) {
    return '\"$name\" deebi\'ee ka\'umsuu hin danda\'amu: kutaan \"$existingName\" jedhu duraan danda\'aa dha.';
  }

  @override
  String get categoriesNavLabel => 'Kutaalee';

  @override
  String get itemsTitle => 'Meeshaalee';

  @override
  String get itemsEmpty =>
      'Hanga ammaa meeshaaleen hin jiran. + tuqii itti dabaluu.';

  @override
  String get itemAddButton => 'Meeshaa dabaluu';

  @override
  String get itemAddTitle => 'Meeshaa haaraa';

  @override
  String get itemEditTitle => 'Meeshaa sirreessi';

  @override
  String get itemNameLabel => 'Maqaa meeshaa';

  @override
  String get itemNameHint => 'Fkn: Kooka-Koolaa 300ml';

  @override
  String get itemCategoryLabel => 'Kutaa';

  @override
  String get itemCategoryHint => 'Kutaa filadhu';

  @override
  String get itemNoCategoriesMessage => 'Kutaaleen hin jiran';

  @override
  String get itemNoCategoriesHint =>
      'Maaloo meeshaalee dabaluun dura jalqaba kutaa uumi.';

  @override
  String get itemCategoriesLoadError => 'Kutaalee fe\'uun hin milkoofne.';

  @override
  String get itemCategoryInactiveLabel => '(dhaabbate)';

  @override
  String get itemCategoryInactiveCanMove =>
      'Kutaan meeshaa kanaa dhaabbateera. Gara kutaa danda\'aa ta\'etti jijjiiruu dandeessa.';

  @override
  String get itemCreateCategoryButton => 'Kutaa uumi';

  @override
  String get itemUnitOfMeasureLabel => 'Safartuu';

  @override
  String get itemUnitOfMeasureHint => 'Fkn: muraa, kiloo, litira';

  @override
  String get itemUnitOtherOption => 'Kan biraa (dhuunfaa)';

  @override
  String get itemUnitCustomLabel => 'Safartuu dhuunfaa';

  @override
  String get itemUnitCustomHint => 'Safartuu dhuunfaa galchi';

  @override
  String get itemUnitPiece => 'Muraa';

  @override
  String get itemUnitKg => 'Kiiloogiramii';

  @override
  String get itemUnitGram => 'Giramii';

  @override
  String get itemUnitLiter => 'Liitira';

  @override
  String get itemUnitMl => 'Miililiitira';

  @override
  String get itemUnitMeter => 'Meetira';

  @override
  String get itemUnitCm => 'Seentiimitira';

  @override
  String get itemUnitBox => 'Saanduqa';

  @override
  String get itemUnitPack => 'Paakeeta';

  @override
  String get itemUnitBag => 'Korojoo';

  @override
  String get itemUnitBottle => 'Qaruuraa';

  @override
  String get itemUnitDozen => 'Kudha lama';

  @override
  String itemSellingPriceLabel(String currency) {
    return 'Gatii gurgurtaa ($currency)';
  }

  @override
  String get itemSellingPriceHint => '0.00';

  @override
  String get itemReorderThresholdLabel => 'Daangaa irra deebi\'anii ajajuu';

  @override
  String get itemReorderThresholdHint => '0';

  @override
  String get itemBarcodeLabel => 'Baarkoodii (filannoo)';

  @override
  String get itemBarcodeHint => 'Baarkoodii galchi';

  @override
  String get itemSaveButton => 'Kuusi';

  @override
  String get itemCancelButton => 'Dhiisi';

  @override
  String get itemDeactivateTitle => 'Meeshaa dhaabi';

  @override
  String itemDeactivateConfirm(String name) {
    return '\"$name\" dhaabuu barbaaddaa? Kun gurgurtaa haaraa irraa ni dhoksa garuu ragaa seenaa ni kuusa.';
  }

  @override
  String get itemDeactivateButton => 'Dhaabi';

  @override
  String get itemErrorNameEmpty => 'Maqaan duwwaa ta\'uu hin danda\'u.';

  @override
  String get itemErrorNameTooLong => 'Maqaan dheeraadha (hamma 100 qubee).';

  @override
  String get itemErrorCategoryNotSelected => 'Maaloo kutaa filadhu.';

  @override
  String get itemErrorCategoryMustBeActive => 'Maaloo kutaa danda\'aa filadhu.';

  @override
  String get itemErrorUnitEmpty => 'Safartuu duwwaa ta\'uu hin danda\'u.';

  @override
  String get itemErrorPriceInvalid => 'Maaloo gatii sirrii galchi.';

  @override
  String get itemErrorPriceNegative =>
      'Gatiin neegatiivii ta\'uu hin danda\'u.';

  @override
  String get itemErrorPriceZero => 'Gatiin zeeroo ol ta\'uu qaba.';

  @override
  String get itemErrorThresholdInvalid => 'Maaloo daangaa sirrii galchi.';

  @override
  String get itemErrorThresholdNegative =>
      'Daangaan neegatiivii ta\'uu hin danda\'u.';

  @override
  String get itemErrorThresholdFractional =>
      'Safartuu kun hamma caccabaa hin hayyamu. Maaloo lakkoofsa guutuu galchi.';

  @override
  String get itemsNavLabel => 'Meeshaalee';

  @override
  String get itemsLoadingMessage => 'Meeshaalee fe\'aa jira...';

  @override
  String get itemsErrorMessage => 'Meeshaalee fe\'uun hin milkoofne';

  @override
  String get itemsEmptyOwner => 'Hanga ammaa meeshaaleen hin jiran';

  @override
  String get itemsEmptyOwnerMessage =>
      'Meeshaa kee jalqabaa dabaluuf bifa + armaan gadii tuqi';

  @override
  String get itemsEmptyStaff => 'Hanga ammaa meeshaaleen hin jiran';

  @override
  String get itemsEmptyStaffMessage =>
      'Meeshaaleen yommuu dabalamaniitti asitti mul\'atu';

  @override
  String get itemShowInactive => 'Kan hin socho\'ine agarsiisi';

  @override
  String get itemInactiveLabel => 'Hin socho\'u';

  @override
  String get itemReactivateTitle => 'Meeshaa kakaasi';

  @override
  String itemReactivateNameConflict(String name, String existingName) {
    return '\"$name\" kakaasuu hin danda\'amu: meeshaan \"$existingName\" jedhu duraan danda\'aa dha.';
  }

  @override
  String get itemDeactivateFormButton => 'Meeshaa dhaabi';

  @override
  String itemDeactivateFormConfirm(String name) {
    return '\"$name\" dhaabuu barbaaddaa? As booda tarreewwan keessatti hin mul\'atu, akkasumas gurgurtaa ykn galcha kuusaaf hin argamu. Ragaan seenaa eegama.';
  }

  @override
  String get formCloseTooltip => 'Cufii';

  @override
  String get itemsRetryButton => 'Irra deebi\'ii yaali';

  @override
  String get itemNoCategoryLabel => 'Ramaddii hin jiru';

  @override
  String itemsActiveHeading(int count) {
    return 'Meeshaalee socho\'aa ($count)';
  }

  @override
  String itemsInactiveHeading(int count) {
    return 'Meeshaalee hin socho\'ine ($count)';
  }

  @override
  String get itemsNoInactiveNote => 'Meeshaalee hin socho\'ine hin jiran';

  @override
  String get itemPhotoSectionTitle => 'Suuraa';

  @override
  String get itemPhotoAddButton => 'Suuraa dabali';

  @override
  String get itemPhotoSourceCamera => 'Suuraa fuudhi';

  @override
  String get itemPhotoSourceGallery => 'Kuusaa irraa filadhu';

  @override
  String get itemPhotoChangeButton => 'Suuraa jijjiiri';

  @override
  String get itemPhotoRemoveButton => 'Haqii';

  @override
  String get itemPhotoRemoveConfirmTitle => 'Suuraa haqii';

  @override
  String get itemPhotoRemoveConfirm =>
      'Suuraa kana haquuf barbaaddaa? Gocha kun deebi\'ee hin danda\'amu.';

  @override
  String get itemPhotoPlaceholder => 'Suuraa hin jiru';

  @override
  String get itemPhotoProcessing => 'Suuraa qopheessaa jira...';

  @override
  String get itemPhotoUploading => 'Suuraan ergamaa jira...';

  @override
  String get itemPhotoSuccess => 'Suuraan milkaa\'inaan haaromfameera';

  @override
  String get itemPhotoError => 'Hojiin suuraa hin milkoofne';

  @override
  String get itemPhotoUploadButton => 'Ergi';

  @override
  String get itemPhotoCancelButton => 'Dhiisi';

  @override
  String get itemPhotoErrorProcessing =>
      'Suuraa qopheessuu hin danda\'amu. Maaloo suuraa biraa yaali.';

  @override
  String get itemPhotoUploadError =>
      'Suuraa erguu hin milkoofne. Maaloo walitti qunnamtii kee mirkaneessiitii ammas yaali.';

  @override
  String get itemPhotoSizeWarning => 'Suuraan guddaan gara 512px jijjirama.';

  @override
  String get itemPhotoIneligibleDirty =>
      'Suuraa haaromsuun hin danda\'amu: meeshaan jijjiirama eegaa jira. Maaloo walsimsiinsi akka xumuramuu eegi.';

  @override
  String get itemPhotoIneligibleMissing =>
      'Suuraa haaromsuun hin danda\'amu: meeshaan hin argamne. Maaloo haaromsii ammas yaali.';

  @override
  String get stockTitle => 'Kuusaa';

  @override
  String get stockEmpty =>
      'Ammallee meeshaaleen hin jiran. Jalqaba meeshaalee dabalaa.';

  @override
  String get stockAddButton => 'Kuusaa dabaluu';

  @override
  String get stockBatchesButton => 'Walitti qabamtoota';

  @override
  String get stockAddTitle => 'Kuusaa dabaluu';

  @override
  String get stockQuantityLabel => 'Hamma';

  @override
  String get stockQuantityHint => '0';

  @override
  String stockCostPerUnitLabel(String currency) {
    return 'Tokkoo tokkoo gatii ($currency)';
  }

  @override
  String get stockCostPerUnitHint => '0.00';

  @override
  String stockTotalCostLabel(String amount) {
    return 'Walii galaa baasii: $amount';
  }

  @override
  String get stockSaveButton => 'Olkaa\'i';

  @override
  String get stockCancelButton => 'Haquu';

  @override
  String get stockBatchesTitle => 'Walitti qabamtoota kuusaa';

  @override
  String get stockBatchesEmpty => 'Ammallee walitti qabamtoota hin jiran.';

  @override
  String get stockBatchReceivedLabel => 'Fudhatame';

  @override
  String get stockBatchRemainingLabel => 'Hafe';

  @override
  String get stockBatchCostLabel => 'Tokkoo tokkoo gatii';

  @override
  String get stockBatchStatusUntouched => 'Hin tuqamne';

  @override
  String get stockBatchStatusPartiallySold => 'Kutaa gurgurfame';

  @override
  String get stockBatchStatusVoided => 'Haqame';

  @override
  String get stockVoidButton => 'Haquu';

  @override
  String get stockVoidTitle => 'Walitti qabamaa haquu';

  @override
  String get stockVoidConfirm =>
      'Walitti qabamaa kana haquuf barbaaddaa? Kun deebi\'uu hin danda\'u.';

  @override
  String get stockVoidSuccess => 'Walitti qabamaan milkaa\'inaan haqame.';

  @override
  String get stockVoidErrorAlreadyVoided =>
      'Walitti qabamaan kun duraan haqameera.';

  @override
  String get stockVoidErrorPartiallyConsumed =>
      'Walitti qabamaa kutaadhaan itti fayyadame haquu hin danda\'amu.';

  @override
  String get stockStatusOutOfStock => 'Kuusaan dhumeeera';

  @override
  String get stockStatusLow => 'Gadi bu\'aa';

  @override
  String get stockStatusOk => 'Gaarii';

  @override
  String get stockErrorQuantityInvalid => 'Maaloo hamma sirrii galchi.';

  @override
  String get stockErrorQuantityZero => 'Hamma zeeroo ol ta\'uu qaba.';

  @override
  String get stockErrorQuantityFractional =>
      'Safartuu kanaaf hamma caccabaa hin hayyamu.';

  @override
  String get stockErrorCostInvalid => 'Maaloo gatii sirrii galchi.';

  @override
  String get stockErrorCostZero => 'Tokkoo tokkoo gatii zeeroo ol ta\'uu qaba.';

  @override
  String get stockErrorItemNotFound => 'Meeshaan hin argamne.';

  @override
  String get stockErrorItemInactive =>
      'Gara meeshaa hin socho\'ine kuusaa dabaluu hin danda\'amu.';

  @override
  String get stockAddSuccess => 'Kuusaan milkaa\'inaan dabalame.';

  @override
  String get stockNavLabel => 'Kuusaa';

  @override
  String get navHome => 'Mana';

  @override
  String get navItems => 'Meeshaalee';

  @override
  String get navStock => 'Kuusaa';

  @override
  String get navMore => 'Dabalata';

  @override
  String get offlineBannerMessage =>
      'Jijjiiramoonni meeshaa kana irratti olkaa\'amaniiru, yeroo interneetiin deebi\'anitti walsimsifama';

  @override
  String get settingsLanguage => 'Afaan';

  @override
  String get signOut => 'Ba\'i';

  @override
  String get cancel => 'Haqii';

  @override
  String get retry => 'Irra deebi\'ii yaali';

  @override
  String get emptyStateNoData => 'Odeeffannoon amma hin jiru';

  @override
  String get errorViewMessage => 'Dogoggorri uumame';

  @override
  String get loadingMessage => 'Fe\'aa jira...';

  @override
  String homeGreeting(String name) {
    return 'Akkam, $name';
  }

  @override
  String get homeRoleOwner => 'Abbaa';

  @override
  String get homeRoleStaff => 'Hojjetaa';

  @override
  String get homeQuickActions => 'Gocha saffisaa';

  @override
  String get authErrorInvalidCredentials =>
      'Imeelii ykn jecha iccitii sirrii miti. Maaloo mirkaneessi ergasii yaali.';

  @override
  String get authErrorEmailNotConfirmed =>
      'Maaloo seenuu kee dura teessoo imeelii kee mirkaneessi. Hidhannoo mirkaneessaa argachuuf saanduqa ergaa kee ilaali.';

  @override
  String get authErrorUserAlreadyExists =>
      'Akkaawuntiin imeelii kanaan duraan ni jira. Bakka buudhaan seenuun yaali.';

  @override
  String get authErrorWeakPassword =>
      'Jecha iccitii baay\'ee dadhabaa dha. Maaloo yoo xiqqaate qubee 6 fayyadami.';

  @override
  String get authErrorRateLimited =>
      'Yaaliin baay\'ee. Maaloo xiqqoo eegi ergasii yaali.';

  @override
  String get authErrorNetwork =>
      'Dogoggora neetworkii. Maaloo walitti dhufeenya interneetii kee mirkaneessi ergasii yaali.';

  @override
  String get authErrorUnknown =>
      'Dogoggorri hin eegamnetu uumameera. Maaloo irra deebi\'ii yaali.';

  @override
  String get authErrorEmailRequired => 'Imeeliin barbaachisaa dha.';

  @override
  String get authErrorEmailInvalid => 'Maaloo teessoo imeelii sirrii galchi.';

  @override
  String get authErrorPasswordTooShort =>
      'Jecha iccitii yoo xiqqaate qubee 6 ta\'uu qaba.';

  @override
  String get authErrorBusinessNameRequired =>
      'Maqaan daldalaa barbaachisaa dha.';

  @override
  String get authErrorFullNameRequired => 'Maqaan guutuun barbaachisaa dha.';

  @override
  String get passwordVisibilityShow => 'Jecha iccitii agarsiisi';

  @override
  String get passwordVisibilityHide => 'Jecha iccitii dhoksi';

  @override
  String get forgotPasswordTitle => 'Jecha Iccitii Irraanfatte';

  @override
  String get forgotPasswordButton =>
      'Hidhannoo Irra Deebi\'ii Jalqabsiisaa Ergi';

  @override
  String get forgotPasswordEmailSent =>
      'Yoo akkaawuntiin imeelii kanaan jiraate, hidhannoon jecha iccitii irra deebi\'ii jalqabsiisaa yeroo gabaabaa keessatti ni dhufa.';

  @override
  String get forgotPasswordBackToLogin => 'Gara Seenuutti Deebi\'i';

  @override
  String get resetPasswordTitle => 'Jecha Iccitii Haaraa Galchi';

  @override
  String get resetPasswordNewPasswordLabel => 'Jecha Iccitii Haaraa';

  @override
  String get resetPasswordConfirmPasswordLabel => 'Jecha Iccitii Mirkaneessi';

  @override
  String get resetPasswordSubmitButton => 'Jecha Iccitii Haaromsi';

  @override
  String get resetPasswordSuccess =>
      'Jecha iccitiin milkaa\'inaan haaromfameera. Amma jecha iccitii haaraa keessaniin seenuu dandeessu.';

  @override
  String get resetPasswordExpiredSession =>
      'Hidhannoon irra deebi\'ii jalqabsiisaa kun yeroon isaa darbeera ykn sirrii miti. Maaloo haaraa gaafadhaa.';

  @override
  String get resetPasswordBackToLogin => 'Gara Seenuutti Deebi\'i';

  @override
  String get resetPasswordRequestNew => 'Hidhannoo Haaraa Gaafadhu';
}
