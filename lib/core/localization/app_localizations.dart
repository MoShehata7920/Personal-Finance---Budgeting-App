import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  const AppLocalizations(this.locale);

  bool get isArabic => locale.languageCode == 'ar';

  static AppLocalizations of(BuildContext context) {
    final locale = Localizations.maybeLocaleOf(context) ?? const Locale('en');
    return AppLocalizations(locale);
  }

  String tr(String key) {
    final map = isArabic ? _ar : _en;
    return map[key] ?? _en[key] ?? key;
  }

  static const Map<String, String> _en = {
    // App & Nav
    'app_name': 'Budget Master',
    'home': 'Home',
    'activity': 'Activity',
    'wealth': 'Wealth',
    'settings': 'Settings',
    'good_morning': 'Good morning,',
    'good_afternoon': 'Good afternoon,',
    'good_evening': 'Good evening,',

    // Hero Card & Home
    'net_balance': 'Monthly Net Balance',
    'total_net_worth': 'Total Net Worth',
    'net_worth_short': 'Net Worth',
    'budget': 'Funds',
    'set_budget': 'Set Budget',
    'income': 'Income',
    'expenses': 'Expenses',
    'left_to_spend': 'left to spend',
    'over_budget_by': 'Over budget by',
    'add_expense': 'Add Expense',
    'add_income': 'Add Income',
    'recent_activity': 'Recent Activity',
    'see_all': 'See all',
    'budget_health': 'Budget Health',
    'manage': 'Manage',
    'safe_per_day': 'Safe / Day',
    'avg_per_day': 'Avg / Day',
    'saved': 'Saved',
    'spending_trend': 'Spending Trend',
    'last_7_days': 'Last 7 days total',
    'week': 'Week',
    'month': 'Month',
    'month_total': 'Month total',
    'category_breakdown': 'Spending by Category',
    'no_activity_month': 'No activity this month yet',
    'tap_plus_hint': 'Tap the + button below to record your first entry.',

    // Quick Action Sheet
    'quick_action': 'Quick Action',
    'quick_action_sub': 'Log any money movement in 1 tap',
    'expense_sub': 'Food, bills, shopping',
    'income_sub': 'Salary, freelance, bonus',
    'debt_iou': 'Debt / IOU',
    'debt_sub': 'Owed to me or I owe',
    'gold_assets': 'Gold & Assets',
    'assets_sub': 'Gold, cash, investments',
    'monthly_checkin': 'Monthly Wealth Check-In',
    'checkin_sub': 'Set start balance, end goal, or close month',

    // Monthly Check-In
    'live_tracker': 'Live Progress Tracker',
    'month_closed': 'Month Closed',
    'goal_met': 'Goal Met!',
    'of_goal': 'of Goal',
    'start': 'Start',
    'now_est': 'Now (Est.)',
    'actual_end': 'Actual End',
    'end_goal': 'End Goal',
    'edit_start_goal': 'Edit Start / Goal',
    'set_end_balance': 'Set End Balance',
    'update_end': 'Update End',
    'checkin_empty_sub':
        'Assign your starting money & desired end-of-month goal to track how you\'re doing.',
    'ahead_of_goal': 'Ahead of goal by',
    'away_from_goal': 'away from your goal',
    'below_goal_badge': 'Below Goal!',
    'on_track_badge': 'On Track',
    'overspent_below_goal': 'Overspent! Below your goal by',
    'safe_above_goal': 'Safe to spend above goal:',
    'vs_start': 'vs start',
    'save_checkin': 'Save Monthly Check-In',

    // Wealth Tabs
    'goals': 'Goals',
    'assets': 'Assets',
    'debts': 'Debts',
    'month_money': 'This Month\'s Money',
    'add_money': 'Add Money',
    'month_money_sub': 'Calculated from this month\'s starting money & income',
    'money_received_this_month': 'Money Added This Month',
    'no_money_added_month':
        'No money added for this month yet. Tap + Add Money whenever you receive income.',
    'starting_money': 'Starting Money',
    'starting_money_optional': 'Starting Money This Month (optional)',
    'category_limits': 'Category Limits',
    'edit': 'Edit',
    'add': 'Add',
    'spent': 'Spent',
    'left': 'Left',
    'over': 'Over',
    'cancel': 'Cancel',
    'save': 'Save',
    'delete': 'Delete',

    // Assets
    'total_assets': 'Total Valuable Assets',
    'add_asset': 'Add Asset',
    'net_worth_combined': 'Net Worth (Cash + Assets)',
    'assets_empty_title': 'Add Gold & Valuable Assets',
    'assets_empty_sub':
        'Track gold grams, silver, cash reserves, stocks, crypto, or real estate and see your real net worth.',
    'add_first_asset': 'Add First Asset',
    'tap_to_view': 'Tap to view',

    // Debts
    'net_debt_position': 'Net Debt Position',
    'add_entry': 'Add Entry',
    'owed_to_me': 'Owed to Me',
    'i_owe': 'I Owe',
    'all': 'All',
    'settled': 'Settled',
    'record_payment': 'Record Payment',
    'mark_paid': 'Mark Paid',
    'debts_empty_title': 'No debts or IOUs here',
    'debts_empty_sub':
        'Keep track of money you lent to friends or money you owe, with due dates and partial payments.',

    // Goals
    'total_saved_goals': 'Total Saved in Goals',
    'new_goal': 'New Goal',
    'add_funds': 'Add Funds',
    'goals_empty_title': 'Start saving toward a goal',
    'goals_empty_sub':
        'Create goals for an emergency fund, travel, or a big purchase and track every contribution.',
    'create_first_goal': 'Create First Goal',

    // Activity
    'all_time': 'All Time',
    'all_time_history': 'All Time History',
    'net': 'Net',
    'search_hint': 'Search category, note, or payment method...',
    'today': 'Today',
    'yesterday': 'Yesterday',
    'no_matching_tx': 'No matching transactions',
    'add_transaction': 'Add Transaction',

    // Settings & Onboarding
    'preferences': 'Preferences',
    'dark_mode': 'Dark Mode',
    'dark_theme_sub': 'Obsidian dark theme',
    'light_theme_sub': 'Clean light theme',
    'language': 'Language',
    'biometric_lock': 'Biometric App Lock',
    'biometric_lock_sub': 'Unlock with Fingerprint, Face ID, or PIN',
    'biometric_reason_unlock': 'Verify your identity to unlock Budget Master',
    'biometric_reason_enable': 'Authenticate to enable Biometric App Lock',
    'biometric_reason_disable': 'Authenticate to disable Biometric App Lock',
    'biometric_unavailable': 'Biometrics or device lock is not set up on this device.',
    'biometric_failed': 'Authentication was cancelled or failed.',
    'app_locked_title': 'Budget Master is Locked',
    'app_locked_sub': 'Use your fingerprint, Face ID, or device PIN to continue.',
    'unlock_biometrics': 'Unlock with Biometrics',
    'currency': 'Currency',
    'planning_reports': 'Planning & Reports',
    'export_pdf': 'Export PDF Statement',
    'export_pdf_sub': 'Print or share your financial summary',
    'budget_control': 'Data & Categories',
    'budget_control_sub': 'Manage categories & reset data',
    'manage_categories': 'Manage Categories',
    'manage_categories_sub': 'Add, edit limits, or remove categories',
    'app_section': 'App',
    'app_guide_title': 'How to Use Budget Master',
    'app_guide_sub': 'Quick 6-step guide to all features',
    'guide_banner_title': 'New here? Quick App Tour',
    'guide_banner_sub': 'Learn how to track monthly money, gold, debts & goals in 30 seconds.',
    'start_tour': 'View Guide',
    'previous': 'Back',
    'next': 'Next',
    'got_it': 'Got it!',
    'about_app': 'About App',
    'reset_sign_out': 'Reset & Sign Out',
    'reset_sign_out_sub': 'Clears profile and all financial records',
    'welcome_badge': 'Welcome to Budget Master',
    'onboarding_title': 'Personalize your\nfinance space',
    'onboarding_sub':
        'We\'ve pre-loaded helpful categories so you can start tracking immediately.',
    'photo_optional': 'Photo is optional',
    'your_name': 'Your name',
    'preferred_currency': 'Preferred Currency',
    'preferred_language': 'Preferred Language',
    'monthly_budget_goal': 'Monthly Budget Goal (optional)',
    'get_started': 'Get Started',
  };

  static const Map<String, String> _ar = {
    // App & Nav
    'app_name': 'مدير الميزانية',
    'home': 'الرئيسية',
    'activity': 'المعاملات',
    'wealth': 'الثروة',
    'settings': 'الإعدادات',
    'good_morning': 'صباح الخير،',
    'good_afternoon': 'مساء الخير،',
    'good_evening': 'مساء النور،',

    // Hero Card & Home
    'net_balance': 'صافي رصيد الشهر',
    'total_net_worth': 'إجمالي صافي الثروة',
    'net_worth_short': 'صافي الثروة',
    'budget': 'الأموال',
    'set_budget': 'تحديد الميزانية',
    'income': 'الدخل',
    'expenses': 'المصروفات',
    'left_to_spend': 'متبقي للصرف',
    'over_budget_by': 'تجاوزت الميزانية بمقدار',
    'add_expense': 'إضافة مصروف',
    'add_income': 'إضافة دخل',
    'recent_activity': 'أحدث المعاملات',
    'see_all': 'عرض الكل',
    'budget_health': 'حالة الميزانية',
    'manage': 'إدارة',
    'safe_per_day': 'الحد اليومي',
    'avg_per_day': 'المتوسط اليومي',
    'saved': 'الادخار',
    'spending_trend': 'مخطط الإنفاق',
    'last_7_days': 'إجمالي آخر ٧ أيام',
    'week': 'أسبوع',
    'month': 'شهر',
    'month_total': 'إجمالي الشهر',
    'category_breakdown': 'الإنفاق حسب الفئة',
    'no_activity_month': 'لا توجد معاملات هذا الشهر بعد',
    'tap_plus_hint': 'اضغط على زر + بالأسفل لتسجيل أول معاملة.',

    // Quick Action Sheet
    'quick_action': 'إجراء سريع',
    'quick_action_sub': 'سجّل أي حركة مالية بضغطة واحدة',
    'expense_sub': 'طعام، فواتير، تسوق',
    'income_sub': 'راتب، عمل حر، مكافأة',
    'debt_iou': 'الديون والسلف',
    'debt_sub': 'لك عند الآخرين أو عليك',
    'gold_assets': 'الذهب والأصول',
    'assets_sub': 'ذهب، كاش، استثمارات',
    'monthly_checkin': 'متابعة رصيد الشهر',
    'checkin_sub': 'حدد رصيد البداية، الهدف، أو رصيد النهاية',

    // Monthly Check-In
    'live_tracker': 'متابعة مباشرة',
    'month_closed': 'تم إغلاق الشهر',
    'goal_met': 'تحقق الهدف!',
    'of_goal': 'من الهدف',
    'start': 'البداية',
    'now_est': 'الآن (تقديري)',
    'actual_end': 'النهاية الفعلي',
    'end_goal': 'هدف النهاية',
    'edit_start_goal': 'تعديل البداية / الهدف',
    'set_end_balance': 'تسجيل رصيد النهاية',
    'update_end': 'تحديث النهاية',
    'checkin_empty_sub':
        'سجّل المبلغ في بداية الشهر وهدفك لنهاية الشهر لتعرف كيف تسير دائماً.',
    'ahead_of_goal': 'متقدم عن الهدف بمقدار',
    'away_from_goal': 'متبقي للوصول لهدفك',
    'below_goal_badge': 'أقل من الهدف!',
    'on_track_badge': 'ضمن الهدف',
    'overspent_below_goal': 'تجاوزت الصرف! أقل من هدفك بمقدار',
    'safe_above_goal': 'متاح للصرف فوق الهدف:',
    'vs_start': 'عن البداية',
    'save_checkin': 'حفظ متابعة الشهر',

    // Wealth Tabs
    'goals': 'الأهداف',
    'assets': 'الأصول',
    'debts': 'الديون',
    'month_money': 'أموال هذا الشهر',
    'add_money': 'إضافة مبلغ',
    'month_money_sub': 'تُحسب تلقائياً من رصيد البداية والدخل المضاف لهذا الشهر فقط',
    'money_received_this_month': 'المبالغ المضافة هذا الشهر',
    'no_money_added_month':
        'لم يتم إضافة أموال لهذا الشهر بعد. اضغط إضافة مبلغ كلما استلمت دخلاً.',
    'starting_money': 'رصيد بداية الشهر',
    'starting_money_optional': 'المبلغ المتاح لبداية هذا الشهر (اختياري)',
    'category_limits': 'حدود الفئات',
    'edit': 'تعديل',
    'add': 'إضافة',
    'spent': 'المصروف',
    'left': 'المتبقي',
    'over': 'تجاوز',
    'cancel': 'إلغاء',
    'save': 'حفظ',
    'delete': 'حذف',

    // Assets
    'total_assets': 'إجمالي الأصول القيمة',
    'add_asset': 'إضافة أصل',
    'net_worth_combined': 'صافي الثروة (النقد + الأصول)',
    'assets_empty_title': 'أضف الذهب والأصول القيمة',
    'assets_empty_sub':
        'تابع جرامات الذهب والفضة والمدخرات النقدية والأسهم والعقارات واعرف صافي ثروتك الحقيقي.',
    'add_first_asset': 'إضافة أول أصل',
    'tap_to_view': 'اضغط للعرض',

    // Debts
    'net_debt_position': 'صافي الديون',
    'add_entry': 'إضافة دين',
    'owed_to_me': 'لي عند الآخرين',
    'i_owe': 'عليّ للآخرين',
    'all': 'الكل',
    'settled': 'مسددة',
    'record_payment': 'تسجيل دفعة',
    'mark_paid': 'تم السداد',
    'debts_empty_title': 'لا توجد ديون مسجلة',
    'debts_empty_sub':
        'سجّل الأموال التي أقرضتها أو التي عليك مع مواعيد الاستحقاق والدفعات الجزئية.',

    // Goals
    'total_saved_goals': 'إجمالي المدخر في الأهداف',
    'new_goal': 'هدف جديد',
    'add_funds': 'إضافة مبلغ',
    'goals_empty_title': 'ابدأ الادخار لهدفك',
    'goals_empty_sub':
        'أنشئ أهدافاً لصندوق الطوارئ أو السفر أو الشراء وتابع تقدمك بسهولة.',
    'create_first_goal': 'إنشاء أول هدف',

    // Activity
    'all_time': 'كل الوقت',
    'all_time_history': 'سجل كل المعاملات',
    'net': 'الصافي',
    'search_hint': 'ابحث بالفئة أو الملاحظة أو طريقة الدفع...',
    'today': 'اليوم',
    'yesterday': 'أمس',
    'no_matching_tx': 'لا توجد معاملات مطابقة',
    'add_transaction': 'إضافة معاملة',

    // Settings & Onboarding
    'preferences': 'التفضيلات',
    'dark_mode': 'الوضع الليلي',
    'dark_theme_sub': 'مظهر داكن مريح للعين',
    'light_theme_sub': 'مظهر فاتح أنيق',
    'language': 'اللغة',
    'biometric_lock': 'قفل التطبيق بالبصمة',
    'biometric_lock_sub': 'الفتح ببصمة الإصبع أو الوجه أو رمز الجهاز',
    'biometric_reason_unlock': 'تحقق من هويتك لفتح مدير الميزانية',
    'biometric_reason_enable': 'تحقق من هويتك لتفعيل قفل التطبيق',
    'biometric_reason_disable': 'تحقق من هويتك لإيقاف قفل التطبيق',
    'biometric_unavailable': 'البصمة أو قفل الشاشة غير مفعل على هذا الجهاز.',
    'biometric_failed': 'تم إلغاء التحقق أو فشل.',
    'app_locked_title': 'التطبيق مقفل',
    'app_locked_sub': 'استخدم بصمة الإصبع أو الوجه أو رمز الجهاز للمتابعة.',
    'unlock_biometrics': 'فتح بالبصمة',
    'currency': 'العملة',
    'planning_reports': 'التخطيط والتقارير',
    'export_pdf': 'تصدير كشف PDF',
    'export_pdf_sub': 'طباعة أو مشاركة ملخصك المالي',
    'budget_control': 'البيانات والفئات',
    'budget_control_sub': 'إدارة الفئات أو إعادة ضبط البيانات',
    'manage_categories': 'إدارة الفئات',
    'manage_categories_sub': 'إضافة وتعديل حدود الفئات أو حذفها',
    'app_section': 'التطبيق',
    'app_guide_title': 'دليل استخدام التطبيق',
    'app_guide_sub': 'شرح سريع لجميع المميزات في ٦ خطوات',
    'guide_banner_title': 'جديد هنا؟ جولة سريعة في التطبيق',
    'guide_banner_sub': 'تعرّف على كيفية متابعة أموال الشهر والذهب والديون في ٣٠ ثانية.',
    'start_tour': 'عرض الدليل',
    'previous': 'السابق',
    'next': 'التالي',
    'got_it': 'فهمت!',
    'about_app': 'عن التطبيق',
    'reset_sign_out': 'مسح البيانات وتسجيل الخروج',
    'reset_sign_out_sub': 'يمسح الملف الشخصي وجميع السجلات المالية',
    'welcome_badge': 'مرحباً بك في مدير الميزانية',
    'onboarding_title': 'خصّص مساحتك\nالمالية بسهولة',
    'onboarding_sub':
        'أضفنا لك فئات جاهزة مسبقاً حتى تبدأ متابعة مصروفاتك فوراً.',
    'photo_optional': 'الصورة الشخصية اختيارية',
    'your_name': 'الاسم',
    'preferred_currency': 'العملة المفضلة',
    'preferred_language': 'اللغة المفضلة',
    'monthly_budget_goal': 'الميزانية الشهرية (اختياري)',
    'get_started': 'ابدأ الآن',
  };
}

extension LocalizationExt on BuildContext {
  String tr(String key) => AppLocalizations.of(this).tr(key);
  bool get isArabic => AppLocalizations.of(this).isArabic;
}
