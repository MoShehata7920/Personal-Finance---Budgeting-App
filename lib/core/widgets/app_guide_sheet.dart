import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:budget_master/core/localization/app_localizations.dart';
import 'package:budget_master/core/resources/color_manager.dart';

class AppGuideSheet extends StatefulWidget {
  const AppGuideSheet({super.key});

  static const String seenKey = 'hasSeenAppGuide';

  static Future<bool> hasSeenGuide() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(seenKey) ?? false;
  }

  static Future<void> markSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(seenKey, true);
  }

  static Future<void> show(BuildContext context) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const AppGuideSheet(),
    );
    await markSeen();
  }

  @override
  State<AppGuideSheet> createState() => _AppGuideSheetState();
}

class _AppGuideSheetState extends State<AppGuideSheet> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  List<_GuideSlide> _slides(BuildContext context) {
    final isAr = context.isArabic;
    return [
      _GuideSlide(
        icon: Icons.add_circle_rounded,
        color: ColorManager.primary,
        badge: isAr ? '١ من ٦ · سريع وسهل' : '1 of 6 · Fast Logging',
        title: isAr ? 'زر (+) لكل شيء بضغطة واحدة' : '1-Tap Universal (+) Button',
        description: isAr
            ? 'اضغط على زر (+) في منتصف الشريط السفلي من أي شاشة لتسجيل مصروف، دخل، دين، أصل ذهبي، أو متابعة رصيد الشهر فوراً.'
            : 'Tap the center (+) button from any screen to instantly log an Expense, Income, Debt/IOU, Gold/Asset, or Monthly Check-In.',
        tip: isAr
            ? 'نصيحة: اضغط على أي معاملة لاحقاً لتعديلها، أو اسحبها لليسار لحذفها مع خيار التراجع.'
            : 'Tip: Tap any transaction to edit it anytime, or swipe left to delete with instant Undo.',
      ),
      _GuideSlide(
        icon: Icons.payments_rounded,
        color: ColorManager.income,
        badge: isAr ? '٢ من ٦ · أموال كل شهر' : '2 of 6 · Monthly Funds',
        title: isAr ? 'كل شهر مستقل بأمواله وتواريخه' : 'Per-Month Money & Income',
        description: isAr
            ? 'عند إضافة دخل أو مبلغ تستلمه، يُضاف تلقائياً مع تاريخ الإضافة إلى أموال ذلك الشهر فقط دون التأثير على الشهور الأخرى.'
            : 'Whenever you receive money, add it as Income with its date. Each month calculates its own available funds, spending, and remaining balance independently.',
        tip: isAr
            ? 'نصيحة: استخدم أسهم الشهور بالأعلى للتنقل ومقارنة أي شهر بسهولة.'
            : 'Tip: Use the month switcher arrows at the top to jump between months.',
      ),
      _GuideSlide(
        icon: Icons.track_changes_rounded,
        color: ColorManager.accent,
        badge: isAr ? '٣ من ٦ · متابعة الشهر' : '3 of 6 · Monthly Check-In',
        title: isAr ? 'رصيد البداية وهدف نهاية الشهر' : 'Start Balance & End-of-Month Goal',
        description: isAr
            ? 'سجّل المبلغ المتاح في بداية الشهر مع تاريخه، وحدد المبلغ الذي تتمنى الوصول إليه بنهاية الشهر لتعرف دائماً كيف تسير.'
            : 'Assign your starting money with its date, set your desired end-of-month goal, and record your actual closing balance at month-end to see live progress.',
        tip: isAr
            ? 'نصيحة: يظهر لك التطبيق تلقائياً كم تبقى للوصول لهدفك أو كم تقدمت عنه.'
            : 'Tip: The progress card shows live status — how close or ahead of your goal you are.',
      ),
      _GuideSlide(
        icon: Icons.workspace_premium_rounded,
        color: ColorManager.warning,
        badge: isAr ? '٤ من ٦ · الأصول والثروة' : '4 of 6 · Gold & Assets',
        title: isAr ? 'تتبع الذهب والأصول وصافي الثروة' : 'Gold, Assets & True Net Worth',
        description: isAr
            ? 'أضف جرامات الذهب أو الفضة أو المدخرات أو الأسهم (الكمية × سعر الوحدة) ليحسب التطبيق قيمتها الإجمالية ويضيفها لصافي ثروتك.'
            : 'Add gold grams, silver, cash reserves, stocks, or real estate using Quantity × Unit Price. The app calculates total value and Combined Net Worth automatically.',
        tip: isAr
            ? 'نصيحة: اضغط على الزر العلوي في بطاقة الرصيد بالرئيسية للتبديل بين رصيد الشهر وإجمالي صافي الثروة.'
            : 'Tip: Tap the top pill on the Home Balance Card to switch between Monthly Balance and Total Net Worth.',
      ),
      _GuideSlide(
        icon: Icons.handshake_rounded,
        color: ColorManager.expense,
        badge: isAr ? '٥ من ٦ · الديون والسلف' : '5 of 6 · Debts & IOUs',
        title: isAr ? 'اعرف ما لك وما عليك بوضوح' : 'Track Money Owed & IOUs',
        description: isAr
            ? 'سجّل الأموال التي لك عند الآخرين أو التي عليك مع مواعيد الاستحقاق، سجّل الدفعات الجزئية، أو أنهِ السداد بضغطة واحدة.'
            : 'Record money someone owes you (Owed to Me) or money you owe (I Owe) with due dates, overdue alerts, partial payments, and one-tap Mark Paid.',
        tip: isAr
            ? 'نصيحة: اضغط على بطاقة الديون في الرئيسية للانتقال مباشرةً لقسم الديون.'
            : 'Tip: Tap the Debts tile on Home to jump straight into your Debts tab.',
      ),
      _GuideSlide(
        icon: Icons.verified_user_rounded,
        color: ColorManager.primary,
        badge: isAr ? '٦ من ٦ · التحليلات والأمان' : '6 of 6 · Insights & Security',
        title: isAr ? 'مخططات تفاعلية، PDF وقفل بالبصمة' : 'Charts, PDF Reports & App Lock',
        description: isAr
            ? 'بدّل بين مخطط الأسبوع والشهر بالكامل، صدّر كشف PDF احترافي، غيّر اللغة والعملة والوضع الليلي، واحمِ بياناتك بقفل البصمة.'
            : 'Switch between Week & Full-Month spending charts, export clean PDF statements, switch Arabic/English or currency anytime, and enable Biometric App Lock in Settings.',
        tip: isAr
            ? 'بياناتك محفوظة بالكامل على جهازك بخصوصية تامة.'
            : 'All your financial data stays private and offline on your device.',
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final slides = _slides(context);
    final isLast = _currentPage == slides.length - 1;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color:
                  isDark ? ColorManager.darkDivider : ColorManager.lightDivider,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(height: 12),

          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.tr('app_guide_title'),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close_rounded, size: 20),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: 6),

          // Swipeable Guide Pages
          SizedBox(
            height: 315,
            child: PageView.builder(
              controller: _pageController,
              itemCount: slides.length,
              onPageChanged: (i) => setState(() => _currentPage = i),
              itemBuilder: (context, index) {
                final s = slides[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 54,
                            height: 54,
                            decoration: BoxDecoration(
                              color: s.color.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(s.icon, color: s.color, size: 28),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 11, vertical: 5),
                            decoration: BoxDecoration(
                              color: s.color.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              s.badge,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: s.color,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        s.title,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        s.description,
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.45,
                          color: isDark
                              ? ColorManager.darkTextSecondary
                              : ColorManager.lightTextSecondary,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: s.color.withValues(alpha: isDark ? 0.14 : 0.08),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: s.color.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.lightbulb_outline_rounded,
                                size: 17, color: s.color),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                s.tip,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  height: 1.35,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 14),

          // Animated Dots Indicator
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(slides.length, (i) {
              final active = i == _currentPage;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: active ? 22 : 7,
                height: 7,
                decoration: BoxDecoration(
                  color: active
                      ? slides[_currentPage].color
                      : (isDark
                          ? ColorManager.darkDivider
                          : ColorManager.lightDivider),
                  borderRadius: BorderRadius.circular(99),
                ),
              );
            }),
          ),
          const SizedBox(height: 18),

          // Back / Next / Got it Buttons
          Row(
            children: [
              if (_currentPage > 0)
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      _pageController.previousPage(
                        duration: const Duration(milliseconds: 240),
                        curve: Curves.easeOut,
                      );
                    },
                    child: Text(context.tr('previous')),
                  ),
                ),
              if (_currentPage > 0) const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: slides[_currentPage].color,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    if (isLast) {
                      Navigator.pop(context);
                    } else {
                      _pageController.nextPage(
                        duration: const Duration(milliseconds: 240),
                        curve: Curves.easeOut,
                      );
                    }
                  },
                  child: Text(
                    isLast ? context.tr('got_it') : context.tr('next'),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GuideSlide {
  final IconData icon;
  final Color color;
  final String badge;
  final String title;
  final String description;
  final String tip;

  const _GuideSlide({
    required this.icon,
    required this.color,
    required this.badge,
    required this.title,
    required this.description,
    required this.tip,
  });
}
