import 'package:flutter/material.dart';

import '../../features/auth/domain/entities/app_user.dart';

class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;

  static const supportedLocales = [
    Locale('en'),
    Locale('ar'),
  ];

  static const delegate = _AppLocalizationsDelegate();

  static AppLocalizations of(BuildContext context) {
    final result = Localizations.of<AppLocalizations>(
      context,
      AppLocalizations,
    );
    assert(result != null, 'AppLocalizations not found in context');
    return result!;
  }

  bool get isArabic => locale.languageCode == 'ar';

  TextDirection get textDirection =>
      isArabic ? TextDirection.rtl : TextDirection.ltr;

  String _value(String en, String ar) => isArabic ? ar : en;

  String get appName => _value('LabMate', 'لاب ميت');
  String get appTagline => _value(
        'Smarter lab preparation and easier result understanding.',
        'استعداد أذكى للفحوصات وفهم أسهل للنتائج.',
      );
  String get language => _value('العربية', 'English');
  String get welcomeTitle =>
      _value('Welcome to LabMate', 'مرحبًا بك في لاب ميت');
  String get welcomeSubtitle => _value(
        'Choose how you want to start your journey.',
        'اختر كيف تريد بدء رحلتك.',
      );
  String patientGreetingTitle(String name) => isArabic
      ? 'مرحبًا، $name'
      : 'Welcome back, $name';
  String get patientGreetingGuestTitle =>
      _value('Welcome to your dashboard', 'مرحبًا بك في لوحتك');
  String get patientGreetingSubtitle => _value(
        'Here is a simple snapshot of your latest health updates and next actions.',
        'هذه نظرة سريعة وبسيطة على آخر تحديثاتك الصحية والخطوات التالية.',
      );
  String get guestMode => _value('Continue as Guest', 'المتابعة كضيف');
  String get login => _value('Login', 'تسجيل الدخول');
  String get register => _value('Register', 'إنشاء حساب');
  String get signInTitle => _value('Sign in', 'تسجيل الدخول');
  String get signInSubtitle => _value(
        'Access your role-based LabMate workspace.',
        'ادخل إلى مساحة عمل لاب ميت حسب دورك.',
      );
  String get forgotPassword =>
      _value('Forgot password?', 'هل نسيت كلمة السر؟');
  String get resetPasswordTitle =>
      _value('Reset password', 'إعادة تعيين كلمة السر');
  String get resetPasswordSubtitle => _value(
        'Enter your email address and we will send you a password reset link.',
        'أدخل بريدك الإلكتروني وسنرسل لك رابطًا لإعادة تعيين كلمة السر.',
      );
  String get sendResetLink =>
      _value('Send reset link', 'إرسال رابط الاستعادة');
  String get resetPasswordEmailSent => _value(
        'If this email is registered, a password reset link has been sent.',
        'إذا كان هذا البريد مسجلًا، فقد تم إرسال رابط إعادة تعيين كلمة السر.',
      );
  String get emailRequired => _value(
        'Please enter your email address',
        'يرجى إدخال بريدك الإلكتروني',
      );
  String get registerTitle => _value('Create account', 'إنشاء حساب');
  String get registerSubtitle => _value(
        'Patients can create an account with email or phone.',
        'يمكن للمريض إنشاء حساب بالبريد الإلكتروني أو الهاتف.',
      );
  String get email => _value('Email', 'البريد الإلكتروني');
  String get phone => _value('Phone', 'الهاتف');
  String get password => _value('Password', 'كلمة المرور');
  String get confirmPassword => _value('Confirm Password', 'تأكيد كلمة المرور');
  String get fullName => _value('Full Name', 'الاسم الكامل');
  String get age => _value('Age', 'العمر');
  String get gender => _value('Gender', 'الجنس');
  String get guestDisclaimer => _value(
        'Guest mode is limited to browsing and basic guidance. Saving results requires an account.',
        'وضع الضيف مخصص للتصفح والإرشادات الأساسية فقط. حفظ النتائج يحتاج إلى حساب.',
      );
  String get firebasePlaceholderNotice => _value(
        'Android Firebase is connected. Enable Email/Password in Firebase Auth, and add iOS/Web options if you target those platforms.',
        'تم ربط Firebase على أندرويد. فعّل البريد الإلكتروني وكلمة المرور في Firebase Auth، وأضف إعدادات iOS وWeb إذا كنت تستهدف هذه المنصات.',
      );
  String get demoAccounts => _value('Demo accounts', 'حسابات تجريبية');
  String get loginIdentifier =>
      _value('Email or phone', 'البريد الإلكتروني أو الهاتف');
  String get logout => _value('Logout', 'تسجيل الخروج');
  String get profile => _value('Profile', 'الملف الشخصي');
  String get saveProfile => _value('Save profile', 'حفظ الملف');
  String get changePassword => _value('Change password', 'تغيير كلمة السر');
  String get changePasswordSubtitle => _value(
        'Update your password securely from your account settings.',
        'حدّث كلمة السر بأمان من إعدادات حسابك.',
      );
  String get currentPassword => _value('Current password', 'كلمة السر الحالية');
  String get newPassword => _value('New password', 'كلمة السر الجديدة');
  String get currentPasswordRequired => _value(
        'Enter your current password',
        'أدخل كلمة السر الحالية',
      );
  String get newPasswordRequired => _value(
        'Enter a new password with at least 6 characters',
        'أدخل كلمة سر جديدة من 6 أحرف على الأقل',
      );
  String get passwordUpdated => _value(
        'Password updated successfully.',
        'تم تحديث كلمة السر بنجاح.',
      );
  String get guestCannotChangePassword => _value(
        'Guest mode does not support password changes.',
        'وضع الضيف لا يدعم تغيير كلمة السر.',
      );
  String get patientDashboard => _value('Patient Dashboard', 'لوحة المريض');
  String get doctorDashboard => _value('Doctor Dashboard', 'لوحة الطبيب');
  String get labExpertDashboard =>
      _value('Lab Expert Dashboard', 'لوحة خبير المختبر');
  String get adminDashboard => _value('Admin Dashboard', 'لوحة المشرف');
  String get adminAccessDenied => _value(
        'Only admin users can access this dashboard.',
        'يمكن لمستخدمي المشرف فقط الوصول إلى هذه اللوحة.',
      );
  String get doctorAccessDenied => _value(
        'Only doctor users can access this dashboard.',
        'يمكن لمستخدمي الطبيب فقط الوصول إلى هذه اللوحة.',
      );
  String get labExpertAccessDenied => _value(
        'Only lab expert users can access this dashboard.',
        'يمكن لمستخدمي خبير المختبر فقط الوصول إلى هذه اللوحة.',
      );
  String get doctorDashboardIntro => _value(
        'Review patient profiles, recent lab results, abnormal indicators, and trends in a read-only clinical view.',
        'راجع ملفات المرضى ونتائج المختبر الحديثة والمؤشرات غير الطبيعية والاتجاهات ضمن عرض سريري للقراءة فقط.',
      );
  String get adminDashboardIntro => _value(
        'Manage users, roles, settings, and review system activity from one place.',
        'أدر المستخدمين والأدوار والإعدادات وراجع نشاط النظام من مكان واحد.',
      );
  String get labExpertDashboardIntro => _value(
        'Manage medical test reference data, preparation guidance, thresholds, and patient-facing educational content.',
        'أدر البيانات المرجعية للفحوصات الطبية وإرشادات التحضير والحدود الحرجة والمحتوى التثقيفي الموجّه للمريض.',
      );
  String get adminStatistics => _value('Statistics', 'الإحصاءات');
  String get adminTotalUsers => _value('Total users', 'إجمالي المستخدمين');
  String get adminTotalLabResults =>
      _value('Total lab results', 'إجمالي نتائج المختبر');
  String get adminTotalMedicalTests =>
      _value('Total medical tests', 'إجمالي الفحوصات الطبية');
  String get adminCriticalResults =>
      _value('Critical results', 'النتائج الحرجة');
  String get adminUsersTitle => _value('Users', 'المستخدمون');
  String get adminNoUsersFound =>
      _value('No users were found.', 'لم يتم العثور على مستخدمين.');
  String get adminLogsTitle => _value('System logs', 'سجل النظام');
  String get adminNoLogsFound => _value(
      'No system logs are available yet.', 'لا توجد سجلات نظام متاحة بعد.');
  String get adminSettingsTitle => _value('App settings', 'إعدادات التطبيق');
  String get adminGuestModeEnabled =>
      _value('Guest mode enabled', 'وضع الضيف مفعّل');
  String get adminMaintenanceMode => _value('Maintenance mode', 'وضع الصيانة');
  String get adminAccountEnabled => _value('Account enabled', 'الحساب مفعّل');
  String get adminAccountDisabled => _value('Account disabled', 'الحساب معطّل');
  String get adminCurrentAccountNotice => _value(
        'Your current admin account cannot be edited here.',
        'لا يمكن تعديل حساب المشرف الحالي من هنا.',
      );
  String get adminRoleUpdated =>
      _value('User role updated.', 'تم تحديث دور المستخدم.');
  String get adminStatusUpdated =>
      _value('User status updated.', 'تم تحديث حالة المستخدم.');
  String get adminSettingsSaved =>
      _value('Settings saved.', 'تم حفظ الإعدادات.');
  String get adminActionFailed => _value(
        'The admin action could not be completed right now.',
        'تعذر إكمال إجراء المشرف حاليًا.',
      );
  String get doctorActionFailed => _value(
        'The doctor action could not be completed right now.',
        'تعذر إكمال إجراء الطبيب حاليًا.',
      );
  String get labExpertActionFailed => _value(
        'The lab expert action could not be completed right now.',
        'تعذر إكمال إجراء خبير المختبر حاليًا.',
      );
  String get cancel => _value('Cancel', 'إلغاء');
  String get save => _value('Save', 'حفظ');
  String get refreshData => _value('Refresh data', 'تحديث البيانات');
  String get all => _value('All', 'الكل');
  String get overview => _value('Overview', 'نظرة عامة');
  String get tests => _value('Tests', 'الفحوصات');
  String get history => _value('History', 'السجل');
  String get role => _value('Role', 'الدور');
  String get guest => _value('Guest', 'ضيف');
  String get patient => _value('Patient', 'مريض');
  String get doctor => _value('Doctor', 'طبيب');
  String get labExpert => _value('Lab Expert', 'خبير مختبر');
  String get admin => _value('Admin', 'مشرف');
  String get signIn => _value('Sign In', 'دخول');
  String get createAccount => _value('Create Account', 'إنشاء الحساب');
  String get searchTestsPlaceholder => _value(
      'Search tests and guidance in Phase 2',
      'سيتم تفعيل البحث والإرشادات في المرحلة الثانية');
  String get historyPlaceholder => _value(
        'Results history, comparison, and charts will be expanded in Phase 4.',
        'سيتم توسيع سجل النتائج والمقارنات والرسوم البيانية في المرحلة الرابعة.',
      );
  String get loadingHistory =>
      _value('Loading result history...', 'جار تحميل سجل النتائج...');
  String get noHistoryYet => _value(
        'No lab results found yet in Firestore for this user.',
        'لا توجد نتائج مخبرية بعد لهذا المستخدم في Firestore.',
      );
  String get guestHistoryNote => _value(
        'Guest mode shows sample history only.',
        'وضع الضيف يعرض سجلًا تجريبيًا فقط.',
      );
  String get historyLoadError => _value(
        'Could not load lab history.',
        'تعذر تحميل سجل النتائج.',
      );
  String get doctorSummaryCard => _value(
        'View patient summaries, abnormal values, and consultation trends.',
        'اعرض ملخصات المرضى والقيم غير الطبيعية واتجاهات الاستشارة.',
      );
  String get doctorPatientsTitle => _value('Patients', 'المرضى');
  String get doctorSearchPatientsHint => _value(
        'Search patients by name or email/phone',
        'ابحث عن المرضى بالاسم أو البريد الإلكتروني أو الهاتف',
      );
  String get doctorNoPatientsFound => _value(
        'No patient users were found.',
        'لم يتم العثور على مستخدمي مرضى.',
      );
  String get doctorNoPatientSearchResults => _value(
        'No patients matched your search.',
        'لم يطابق أي مريض عملية البحث.',
      );
  String get doctorSelectPatientPrompt => _value(
        'Select a patient to view their summary, results, and trends.',
        'اختر مريضًا لعرض ملخصه ونتائجه واتجاهاته.',
      );
  String get doctorOpenPatient => _value(
        'Open summary',
        'افتح الملخص',
      );
  String get doctorPatientSummary => _value(
        'Patient summary',
        'ملخص المريض',
      );
  String get doctorReadOnlyNotice => _value(
        'Read-only access. Lab results cannot be edited from the doctor dashboard.',
        'هذا العرض للقراءة فقط. لا يمكن تعديل نتائج المختبر من لوحة الطبيب.',
      );
  String get doctorLatestResults => _value(
        'Latest lab results',
        'أحدث نتائج المختبر',
      );
  String get doctorAbnormalResults => _value(
        'Abnormal results',
        'النتائج غير الطبيعية',
      );
  String get doctorCriticalResultsTitle => _value(
        'Critical indicators',
        'المؤشرات الحرجة',
      );
  String get doctorFullHistory => _value(
        'Full lab history',
        'سجل المختبر الكامل',
      );
  String get doctorPreparationHistory => _value(
        'Pre-test preparation history',
        'سجل التحضير قبل الفحص',
      );
  String get doctorNoPreparationHistory => _value(
        'No pre-test preparation history is recorded for this patient yet.',
        'لا يوجد سجل تحضير قبل الفحص لهذا المريض حتى الآن.',
      );
  String get doctorNoLatestResults => _value(
        'No recent lab results are available yet.',
        'لا توجد نتائج مختبر حديثة متاحة بعد.',
      );
  String get doctorNoAbnormalResults => _value(
        'No abnormal results were found.',
        'لم يتم العثور على نتائج غير طبيعية.',
      );
  String get doctorNoCriticalResults => _value(
        'No critical indicators were found.',
        'لم يتم العثور على مؤشرات حرجة.',
      );
  String get doctorNoPatientHistory => _value(
        'No lab history is available for this patient yet.',
        'لا يوجد سجل مختبر لهذا المريض بعد.',
      );
  String get doctorNoTrendData => _value(
        'No comparable numeric trend data is available for this patient yet.',
        'لا توجد بيانات اتجاه رقمية قابلة للمقارنة لهذا المريض بعد.',
      );
  String get doctorTotalResults => _value(
        'Total results',
        'إجمالي النتائج',
      );
  String get doctorAbnormalCount => _value(
        'Abnormal',
        'غير طبيعي',
      );
  String get doctorCriticalCount => _value(
        'Critical',
        'حرج',
      );
  String get doctorLatestCollection => _value(
        'Latest collection',
        'آخر جمع',
      );
  String get doctorPatientEnabled => _value(
        'Patient active',
        'المريض نشط',
      );
  String get doctorPatientDisabled => _value(
        'Patient disabled',
        'المريض معطّل',
      );
  String get labExpertSummaryCard => _value(
        'Manage test rules, ranges, instructions, and educational explanations.',
        'أدر قواعد الفحوصات والمديات والتعليمات والشروحات التثقيفية.',
      );
  String get labExpertManagedTestsTitle => _value(
        'Medical tests',
        'الفحوصات الطبية',
      );
  String get labExpertAddTest => _value(
        'Add medical test',
        'إضافة فحص طبي',
      );
  String get labExpertEditTest => _value(
        'Edit medical test',
        'تعديل فحص طبي',
      );
  String get labExpertSearchHint => _value(
        'Search medical tests by name, category, or sample type',
        'ابحث عن الفحوصات الطبية بالاسم أو الفئة أو نوع العينة',
      );
  String get labExpertNoTestsFound => _value(
        'No medical tests were found in Firestore yet.',
        'لم يتم العثور على فحوصات طبية في Firestore بعد.',
      );
  String get labExpertNoSearchResults => _value(
        'No medical tests matched your search.',
        'لم تطابق أي فحوصات طبية عملية البحث.',
      );
  String get labExpertFallbackCatalogNotice => _value(
        'Firestore has no medical tests yet, so this page is showing the local reference dataset fallback. You can add or edit tests here to start building Firestore-managed data.',
        'لا يحتوي Firestore على فحوصات طبية بعد، لذلك تعرض هذه الصفحة قاعدة البيانات المرجعية المحلية الاحتياطية. يمكنك إضافة الفحوصات أو تعديلها هنا لبدء بناء بيانات مُدارة في Firestore.',
      );
  String get labExpertTotalTests =>
      _value('Total tests', 'إجمالي الفحوصات');
  String get labExpertActiveTests =>
      _value('Active tests', 'الفحوصات النشطة');
  String get labExpertInactiveTests =>
      _value('Inactive tests', 'الفحوصات غير النشطة');
  String get labExpertStatusActive => _value('Active', 'نشط');
  String get labExpertStatusInactive => _value('Inactive', 'غير نشط');
  String get labExpertDeactivate => _value('Deactivate', 'تعطيل');
  String get labExpertActivate => _value('Activate', 'تفعيل');
  String get labExpertDeactivateTitle => _value(
        'Deactivate this medical test?',
        'هل تريد تعطيل هذا الفحص الطبي؟',
      );
  String get labExpertActivateTitle => _value(
        'Activate this medical test?',
        'هل تريد تفعيل هذا الفحص الطبي؟',
      );
  String get labExpertDeactivateMessage => _value(
        'This will hide the test from the patient tests search page without deleting its reference data.',
        'سيخفي هذا الفحص من صفحة بحث المريض دون حذف بياناته المرجعية.',
      );
  String get labExpertActivateMessage => _value(
        'This will make the test visible again on the patient tests search page.',
        'سيجعل هذا الفحص ظاهرًا مرة أخرى في صفحة بحث المريض.',
      );
  String get labExpertTestAdded => _value(
        'Medical test added successfully.',
        'تمت إضافة الفحص الطبي بنجاح.',
      );
  String get labExpertTestUpdated => _value(
        'Medical test updated successfully.',
        'تم تحديث الفحص الطبي بنجاح.',
      );
  String get labExpertStatusUpdated => _value(
        'Medical test status updated.',
        'تم تحديث حالة الفحص الطبي.',
      );
  String get labExpertRequiredField => _value(
        'This field is required.',
        'هذا الحقل مطلوب.',
      );
  String get labExpertEnterValidNumber => _value(
        'Enter a valid number.',
        'أدخل رقمًا صحيحًا.',
      );
  String get labExpertNormalRangeValidation => _value(
        'Normal minimum must be less than normal maximum.',
        'يجب أن يكون الحد الأدنى الطبيعي أقل من الحد الأعلى الطبيعي.',
      );
  String get labExpertCriticalLowValidation => _value(
        'Critical low must be less than the normal minimum.',
        'يجب أن تكون القيمة الحرجة المنخفضة أقل من الحد الأدنى الطبيعي.',
      );
  String get labExpertCriticalHighValidation => _value(
        'Critical high must be greater than the normal maximum.',
        'يجب أن تكون القيمة الحرجة المرتفعة أكبر من الحد الأعلى الطبيعي.',
      );
  String get labExpertTestName => _value('Test name', 'اسم الفحص');
  String get unit => _value('Unit', 'الوحدة');
  String get labExpertFastingHours =>
      _value('Fasting hours', 'ساعات الصيام');
  String get labExpertPanelTestToggle => _value(
        'Panel test with no single numeric value',
        'فحص تجميعي بدون قيمة رقمية واحدة',
      );
  String get labExpertPanelTestSubtitle => _value(
        'Use this for tests like CBC where individual components are interpreted separately.',
        'استخدم هذا للفحوصات مثل CBC حيث يتم تفسير المكونات الفردية بشكل منفصل.',
      );
  String get labExpertPreparationInstructions => _value(
        'Preparation instructions',
        'تعليمات التحضير',
      );
  String get labExpertReferenceRangeSection => _value(
        'Reference range and thresholds',
        'المدى المرجعي والحدود الحرجة',
      );
  String get labExpertNormalMin =>
      _value('Normal minimum', 'الحد الأدنى الطبيعي');
  String get labExpertNormalMax =>
      _value('Normal maximum', 'الحد الأعلى الطبيعي');
  String get labExpertCriticalLow =>
      _value('Critical low', 'الحد الحرج المنخفض');
  String get labExpertCriticalHigh =>
      _value('Critical high', 'الحد الحرج المرتفع');
  String get labExpertLowExplanation => _value(
        'Low result explanation',
        'شرح النتيجة المنخفضة',
      );
  String get labExpertHighExplanation => _value(
        'High result explanation',
        'شرح النتيجة المرتفعة',
      );
  String get labExpertOneItemPerLineHint => _value(
        'Enter one item per line',
        'أدخل عنصرًا واحدًا في كل سطر',
      );
  String get adminSummaryCard => _value(
        'Manage users, roles, notifications, integrations, logs, and privacy settings.',
        'أدر المستخدمين والأدوار والإشعارات والتكاملات والسجلات وإعدادات الخصوصية.',
      );
  String get disclaimerTitle => _value('Important disclaimer', 'تنبيه مهم');
  String get disclaimerBody => _value(
        'LabMate provides educational support and rules-based interpretation only. It does not provide medical diagnosis.',
        'يوفر لاب ميت دعمًا تثقيفيًا وتفسيرًا قائمًا على القواعد فقط، ولا يقدم تشخيصًا طبيًا.',
      );
  String get signInToUnlock =>
      _value('Sign in to unlock all features', 'سجل الدخول لفتح كل الميزات');
  String get basePatientFeatures => _value(
        'Guest mode, profile basics, role-aware navigation, and modular patient foundation are ready.',
        'وضع الضيف وأساسيات الملف الشخصي والتنقل حسب الدور والأساس المعياري للمريض جاهزة الآن.',
      );
  String get doctorBaseFeatures => _value(
        'Patient summary, abnormal values, history, and trends entry points are ready for the next phases.',
        'نقاط الدخول لملخص المريض والقيم غير الطبيعية والسجل والاتجاهات جاهزة للمراحل القادمة.',
      );
  String get labBaseFeatures => _value(
        'Medical test management, ranges, thresholds, and explanation review modules are scaffolded.',
        'تم تجهيز بنية إدارة الفحوصات والمديات والحدود الحرجة ومراجعة الشروحات.',
      );
  String get adminBaseFeatures => _value(
        'User, role, content, notification, integration, and settings administration are scaffolded.',
        'تم تجهيز بنية إدارة المستخدمين والأدوار والمحتوى والإشعارات والتكاملات والإعدادات.',
      );
  String get stepsHeartRateComingSoon => _value(
        'Samsung Health connection and vitals cards will be added in later phases.',
        'سيتم إضافة ربط Samsung Health وبطاقات المؤشرات الحيوية في المراحل القادمة.',
      );
  String get noDiagnosis => _value(
        'No diagnosis claims. Consult a qualified healthcare professional.',
        'لا توجد ادعاءات تشخيصية. استشر مختص رعاية صحية مؤهل.',
      );
  String get ageHint => _value('Enter age', 'أدخل العمر');
  String get identifierRequired => _value(
      'Please enter email or phone', 'يرجى إدخال البريد الإلكتروني أو الهاتف');
  String get passwordRequired => _value(
      'Password must be at least 6 characters',
      'يجب أن تكون كلمة المرور 6 أحرف على الأقل');
  String get fullNameRequired =>
      _value('Please enter full name', 'يرجى إدخال الاسم الكامل');
  String get ageRequired => _value('Please enter age', 'يرجى إدخال العمر');
  String get invalidAge => _value('Enter a valid age', 'أدخل عمرًا صحيحًا');
  String get invalidPhone =>
      _value('Enter a valid phone number', 'أدخل رقم هاتف صحيحًا');
  String get invalidEmail =>
      _value('Enter a valid email address', 'أدخل بريدًا إلكترونيًا صحيحًا');
  String get passwordsDoNotMatch =>
      _value('Passwords do not match', 'كلمتا المرور غير متطابقتين');
  String get accountCreated =>
      _value('Account created successfully', 'تم إنشاء الحساب بنجاح');
  String get profileUpdated =>
      _value('Profile updated', 'تم تحديث الملف الشخصي');
  String get incorrectCredentials =>
      _value('Incorrect credentials', 'بيانات الدخول غير صحيحة');
  String get accountBannedMessage => _value(
        'This account has been disabled by the administrator.',
        'هذا الحساب معطّل من قبل الإدارة.',
      );
  String get comingSoon => _value('Coming soon', 'قريبًا');
  String get preTestGuidance =>
      _value('Pre-test guidance', 'إرشادات ما قبل الفحص');
  String get limitedAccess => _value('Limited access', 'وصول محدود');
  String get medicalReferenceIntro => _value(
        'Search the medical reference dataset, review preparation guidance, and safely interpret a numeric result using stored rules.',
        'ابحث في قاعدة البيانات المرجعية للفحوصات وراجع الإرشادات وفسر النتيجة الرقمية بأمان باستخدام القواعد المخزنة.',
      );
  String get searchMedicalTests =>
      _value('Search medical tests', 'ابحث عن فحص طبي');
  String get selectMedicalTest =>
      _value('Select medical test', 'اختر الفحص الطبي');
  String get referenceDataUnavailable => _value(
        'Medical reference data is unavailable right now.',
        'البيانات المرجعية الطبية غير متاحة حاليًا.',
      );
  String get enterResultValue =>
      _value('Enter result value', 'أدخل قيمة النتيجة');
  String get interpretResult => _value('Interpret result', 'فسر النتيجة');
  String get enterNumericValue => _value(
      'Enter a valid numeric value first.', 'أدخل قيمة رقمية صحيحة أولًا.');
  String get normalRange => _value('Normal range', 'المدى الطبيعي');
  String get sampleType => _value('Sample type', 'نوع العينة');
  String get fastingRequirement =>
      _value('Fasting requirement', 'متطلب الصيام');
  String get hours => _value('hours', 'ساعات');
  String get notRequired => _value('Not required', 'غير مطلوب');
  String get foodRestrictions => _value('Food restrictions', 'قيود الطعام');
  String get medicationRestrictions =>
      _value('Medication restrictions', 'قيود الأدوية');
  String get dietAdvice => _value('Diet advice', 'نصائح غذائية');
  String get physicalActivityAdvice =>
      _value('Physical activity advice', 'نصائح النشاط البدني');
  String get generalLifestyleAdvice =>
      _value('General lifestyle advice', 'نصائح نمط الحياة العامة');
  String get noLifestyleRecommendations => _value(
        'No lifestyle recommendations are available for this test yet.',
        'لا توجد توصيات نمط حياة متاحة لهذا الفحص بعد.',
      );
  String get lowResult => _value('Low', 'منخفض');
  String get normalResult => _value('Normal', 'طبيعي');
  String get highResult => _value('High', 'مرتفع');
  String get unavailableResult => _value('Reference only', 'مرجع فقط');
  String get criticalAlert => _value('Critical alert', 'تنبيه حرج');
  String get noMatchingTests =>
      _value('No matching tests found.', 'لم يتم العثور على فحوصات مطابقة.');
  String get historyFlowReady => _value(
        'Saved and sample results are ready for history, comparison, and trend review.',
        'النتائج المحفوظة أو التجريبية جاهزة للمراجعة والمقارنة ومتابعة الاتجاهات.',
      );
  String get compareResults => _value('Compare results', 'قارن النتائج');
  String get selectTestForComparison => _value(
        'Select a test to compare',
        'اختر فحصًا للمقارنة',
      );
  String get collectedOn => _value('Collected on', 'تاريخ الجمع');
  String get resultValue => _value('Result value', 'قيمة النتيجة');
  String get noChange => _value('No change', 'بدون تغير');
  String get increased => _value('Increased', 'ارتفع');
  String get decreased => _value('Decreased', 'انخفض');
  String get latestVsPrevious =>
      _value('Latest vs previous', 'الأحدث مقابل السابق');
  String get latestResult => _value('Latest result', 'أحدث نتيجة');
  String get previousResult => _value('Previous result', 'النتيجة السابقة');
  String get change => _value('Change', 'التغير');
  String get trendChart => _value('Trend chart', 'مخطط الاتجاه');
  String get saveInterpretedResult => _value(
        'Save to history',
        'احفظ في السجل',
      );
  String get savingResult => _value('Saving result...', 'جار حفظ النتيجة...');
  String get resultSavedSuccessfully => _value(
        'Result saved to your history.',
        'تم حفظ النتيجة في سجلك.',
      );
  String get signInToSaveResults => _value(
        'Sign in with a patient account to save lab results.',
        'سجل الدخول بحساب مريض لحفظ نتائج المختبر.',
      );
  String get couldNotSaveResult => _value(
        'Could not save this result right now.',
        'تعذر حفظ هذه النتيجة حاليًا.',
      );
  String get numericTrendInfo => _value(
        'Trends are shown for numeric values only.',
        'تُعرض الاتجاهات للقيم الرقمية فقط.',
      );
  String get historyBackedByFirestore => _value(
        'Signed-in patient results are loaded from Firestore when available.',
        'يتم تحميل نتائج المريض المسجل من Firestore عند توفرها.',
      );
  String get quickResultEntry => _value(
        'Quick result entry',
        'إدخال سريع للنتيجة',
      );
  String get quickActionsTitle => _value(
        'Quick actions',
        'إجراءات سريعة',
      );
  String get patientStatusTitle => _value(
        'Patient status',
        'حالة المريض',
      );
  String get patientStatusGood => _value('Good', 'جيدة');
  String get patientStatusModerate => _value('Moderate', 'متوسطة');
  String get patientStatusCritical => _value('Critical', 'حرجة');
  String get patientStatusNoData => _value('No data', 'لا توجد بيانات');
  String get patientStatusGoodSubtitle => _value(
        'Recent saved results are within normal ranges.',
        'النتائج المحفوظة الأخيرة ضمن الحدود الطبيعية.',
      );
  String get patientStatusModerateSubtitle => _value(
        'Some recent results are low or high and may need follow-up.',
        'بعض النتائج الأخيرة منخفضة أو مرتفعة وقد تحتاج إلى متابعة.',
      );
  String get patientStatusCriticalSubtitle => _value(
        'At least one recent result crossed a critical threshold.',
        'تجاوزت نتيجة حديثة واحدة على الأقل حدًا حرجًا.',
      );
  String get patientStatusNoDataSubtitle => _value(
        'Save lab results to start seeing your status and trends.',
        'احفظ نتائج المختبر لتبدأ برؤية حالتك واتجاهاتك.',
      );
  String get latestResultSummaryTitle => _value(
        'Latest result summary',
        'ملخص آخر نتيجة',
      );
  String get recommendationsTitle => _value(
        'Recommendations',
        'التوصيات',
      );
  String get latestReadingsTitle => _value(
        'Latest tracked readings',
        'أحدث القراءات المتتبعة',
      );
  String get noLabResultsYet => _value(
        'No lab results yet for this account.',
        'لا توجد نتائج مختبر بعد لهذا الحساب.',
      );
  String get noChartDataYet => _value(
        'No repeated numeric results are available yet to draw a trend.',
        'لا توجد نتائج رقمية متكررة بعد لرسم اتجاه.',
      );
  String get noRecommendationsYet => _value(
        'No saved recommendations are available yet.',
        'لا توجد توصيات محفوظة بعد.',
      );
  String get quickResultEntrySubtitle => _value(
        'Interpret and save a patient lab result directly from the overview screen.',
        'فسر واحفظ نتيجة مخبرية للمريض مباشرة من شاشة النظرة العامة.',
      );
  String get recentResults => _value(
        'Recent results',
        'النتائج الأخيرة',
      );
  String get noRecentResults => _value(
        'No saved results yet.',
        'لا توجد نتائج محفوظة بعد.',
      );
  String get panelTestNotice => _value(
        'This is a panel test. Review and save individual components like hemoglobin, WBC, or platelets instead of one numeric value.',
        'هذا فحص تجميعي. راجع واحفظ المكونات الفردية مثل الهيموجلوبين أو WBC أو الصفائح بدل إدخال رقم واحد فقط.',
      );
  String get panelTestNoSingleValue => _value(
        'This test does not use one numeric value.',
        'هذا الفحص لا يستخدم قيمة رقمية واحدة.',
      );
  String get testCategory => _value(
        'Category',
        'الفئة',
      );
  String get preparationChecklist => _value(
        'Preparation checklist',
        'قائمة التحضير',
      );
  String get beforeTestSummary => _value(
        'Before test summary',
        'ملخص قبل الفحص',
      );
  String get otherRestrictions => _value(
        'Other restrictions',
        'قيود أخرى',
      );
  String get fastingRequiredLabel => _value(
        'Fasting required',
        'الصيام مطلوب',
      );
  String get noSpecialPreparation => _value(
        'No special preparation is listed for this test.',
        'لا توجد متطلبات تحضير خاصة مدرجة لهذا الفحص.',
      );
  String get coach => _value('Coach', 'المساعد');
  String get medicalCoachTitle => _value(
        'Medical Coach',
        'المساعد الطبي',
      );
  String get medicalCoachDisclaimer => _value(
        'This chat offers general educational guidance only and does not provide medical diagnosis.',
        'هذه المحادثة تقدم إرشادات تعليمية عامة فقط ولا تقدم تشخيصًا طبيًا.',
      );
  String get medicalCoachGreeting => _value(
        'Hello, I am LabMate Coach. Ask me about fasting, test preparation, recent results, food guidance, or activity advice.',
        'مرحبًا، أنا مساعد LabMate. اسألني عن الصيام، التحضير للفحص، النتائج الأخيرة، النصائح الغذائية، أو النشاط البدني.',
      );
  String get askAboutTestsHint => _value(
        'Ask about a test or your latest results...',
        'اسأل عن فحص أو عن آخر نتائجك...',
      );
  String get send => _value('Send', 'إرسال');
  String get coachEmptyState => _value(
        'Try: "How should I prepare for fasting glucose?" or "What should I eat based on my latest results?"',
        'جرّب: "كيف أتحضر لفحص السكر الصائم؟" أو "ماذا آكل حسب آخر نتائجي؟"',
      );
  String get coachFallbackResponse => _value(
        'I can help with test preparation, fasting requirements, sample type, simple result explanations, and general lifestyle guidance. I cannot diagnose conditions.',
        'أستطيع مساعدتك في التحضير للفحوصات، متطلبات الصيام، نوع العينة، الشرح المبسط للنتائج، والإرشادات العامة لنمط الحياة. لا أستطيع تشخيص الحالات.',
      );
  String get coachNoResultsResponse => _value(
        'I could not find saved lab results for this patient yet. Save a result first, then I can summarize general guidance from it.',
        'لم أجد نتائج مخبرية محفوظة لهذا المريض بعد. احفظ نتيجة أولًا ثم أستطيع تلخيص إرشادات عامة بناءً عليها.',
      );
  String get coachPreparationPrefix => _value(
        'Preparation summary',
        'ملخص التحضير',
      );
  String get coachLatestResultsPrefix => _value(
        'Latest saved result',
        'أحدث نتيجة محفوظة',
      );
  String get coachGeneralAdvicePrefix => _value(
        'General guidance',
        'إرشاد عام',
      );
  String get openAiFallbackNotice => _value(
        'OpenAI is not configured right now, so LabMate Coach is using the built-in educational guidance mode.',
        'لم يتم إعداد OpenAI حاليًا، لذلك يستخدم مساعد LabMate وضع الإرشاد التعليمي الداخلي.',
      );
  String get chatFallbackActiveNotice => _value(
        'The OpenAI reply was unavailable, so this answer used the built-in educational guidance.',
        'تعذر الحصول على رد من OpenAI، لذلك تم استخدام الإرشاد التعليمي الداخلي لهذا الرد.',
      );

  String roleLabel(UserRole role) {
    switch (role) {
      case UserRole.patient:
        return patient;
      case UserRole.doctor:
        return doctor;
      case UserRole.labExpert:
        return labExpert;
      case UserRole.admin:
        return admin;
    }
  }

  String genderLabel(ProfileGender gender) {
    switch (gender) {
      case ProfileGender.female:
        return _value('Female', 'أنثى');
      case ProfileGender.male:
        return _value('Male', 'ذكر');
      case ProfileGender.preferNotToSay:
        return _value('Prefer not to say', 'أفضل عدم التحديد');
    }
  }
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => AppLocalizations.supportedLocales.any(
        (supported) => supported.languageCode == locale.languageCode,
      );

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) {
    return false;
  }
}

extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
