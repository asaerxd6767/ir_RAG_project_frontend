import 'package:material_ui/material_ui.dart';

enum AppLanguage { en, ar }

extension AppLanguageX on AppLanguage {
  Locale get locale => switch (this) {
    AppLanguage.en => const Locale('en'),
    AppLanguage.ar => const Locale('ar'),
  };

  String get code => locale.languageCode;
  bool get isArabic => this == AppLanguage.ar;
  String get nativeName => switch (this) {
    AppLanguage.en => 'English',
    AppLanguage.ar => 'العربية',
  };

  static AppLanguage fromCode(String? code) {
    return code == 'ar' ? AppLanguage.ar : AppLanguage.en;
  }
}

class AppStrings {
  const AppStrings._();

  static bool _isAr(BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'ar';

  static String of(BuildContext context, String en, String ar) =>
      _isAr(context) ? ar : en;

  static String appTitle(BuildContext context) =>
      of(context, 'Egyptian Exchange RAG', 'مساعد RAG للبورصة المصرية');

  static String ask(BuildContext context) => of(context, 'Ask', 'اسأل');
  static String corpus(BuildContext context) =>
      of(context, 'Corpus', 'المكتبة');
  static String dataflow(BuildContext context) =>
      of(context, 'Dataflow', 'تدفق البيانات');
  static String evaluate(BuildContext context) =>
      of(context, 'Evaluate', 'التقييم');

  static String ragChat(BuildContext context) =>
      of(context, 'RAG Chat', 'محادثة RAG');
  static String corpusLibrary(BuildContext context) =>
      of(context, 'Corpus Library', 'مكتبة المستندات');
  static String documentDataflow(BuildContext context) =>
      of(context, 'Document Dataflow', 'تدفق معالجة المستند');
  static String evaluation(BuildContext context) =>
      of(context, 'Evaluation', 'التقييم');

  static String workspace(BuildContext context) =>
      of(context, 'WORKSPACE', 'مساحة العمل');
  static String courseLectures(BuildContext context) =>
      of(context, 'COURSE LECTURES & SECTIONS', 'محاضرات وأقسام المقرر');
  static String courseLecturesTitle(BuildContext context) =>
      of(context, 'Course Lectures & Sections', 'محاضرات وأقسام المقرر');
  static String drawerSubtitle(BuildContext context) => of(
    context,
    'Interactive IR/RAG documentation hub with concepts, structures, and live app links.',
    'مركز توثيق تفاعلي لمفاهيم IR/RAG مع البنى والأمثلة وروابط التطبيق.',
  );

  static String ragChatQuery(BuildContext context) =>
      of(context, 'RAG Chat / Query', 'محادثة / سؤال RAG');
  static String askGrounded(BuildContext context) =>
      of(context, 'Ask grounded questions', 'اطرح أسئلة مبنية على المصادر');
  static String preprocessingToVector(BuildContext context) => of(
    context,
    'Preprocessing to vector store',
    'من المعالجة إلى مخزن المتجهات',
  );

  static String courseDoc(BuildContext context) =>
      of(context, 'Course lecture documentation', 'توثيق محاضرات المقرر');
  static String workspaceSubtitle(BuildContext context) => of(
    context,
    'Grounded IR-RAG learning workspace',
    'مساحة تعلم IR-RAG مبنية على المصادر',
  );

  static String openCourseMenu(BuildContext context) =>
      of(context, 'Open course menu', 'فتح قائمة المقرر');
  static String courseDocumentation(BuildContext context) =>
      of(context, 'Course documentation', 'توثيق المقرر');
  static String switchToLight(BuildContext context) =>
      of(context, 'Switch to light mode', 'التبديل إلى الوضع الفاتح');
  static String switchToDark(BuildContext context) =>
      of(context, 'Switch to dark mode', 'التبديل إلى الوضع الداكن');
  static String settings(BuildContext context) =>
      of(context, 'Settings', 'الإعدادات');

  static String language(BuildContext context) =>
      of(context, 'Language', 'اللغة');
  static String english(BuildContext context) =>
      of(context, 'English', 'الإنجليزية');
  static String arabic(BuildContext context) =>
      of(context, 'Arabic', 'العربية');
  static String appLanguage(BuildContext context) =>
      of(context, 'App language', 'لغة التطبيق');

  static String backendSettings(BuildContext context) =>
      of(context, 'Backend settings', 'إعدادات الخادم');
  static String backendSettingsBody(BuildContext context) => of(
    context,
    'Point the app at your Python RAG server. The URL is saved on this device.',
    'وجّه التطبيق إلى خادم Python RAG. يتم حفظ الرابط على هذا الجهاز.',
  );
  static String backendBaseUrl(BuildContext context) =>
      of(context, 'Backend base URL', 'رابط الخادم الأساسي');
  static String cancel(BuildContext context) => of(context, 'Cancel', 'إلغاء');
  static String saveAndTest(BuildContext context) =>
      of(context, 'Save & test', 'حفظ واختبار');

  static String whatsNew(BuildContext context) =>
      of(context, "What's new", 'ما الجديد');
  static String gotIt(BuildContext context) => of(context, 'Got it', 'حسنًا');
}
