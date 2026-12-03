import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/localization/app_locale.dart';
import '../../core/utils/url_launcher_helper.dart';
import '../../data/models/tariff_plan.dart';
import '../../data/repositories/tariff_repository.dart';
import 'disclaimer_screen.dart';

class TariffDetailsScreen extends StatelessWidget {
  const TariffDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = AppLocaleScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final residential = TariffRepository.defaultResidentialTariff;
    final commercial = TariffRepository.commercialTariff;
    final irrigation = TariffRepository.irrigationTariff;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(locale.tr('tariff_title')),
          actions: [
            IconButton(
              icon: const Icon(Icons.info_outline_rounded),
              tooltip: locale.isBangla ? 'দায়মুক্তি' : 'Disclaimer',
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const DisclaimerScreen()));
              },
            ),
          ],
        ),
        body: Column(
          children: [
            // Top Highly Visible Government Source Card
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: _buildTopSourceCard(context, locale, isDark),
            ),

            // Tab Bar
            TabBar(
              isScrollable: false,
              indicatorColor: AppColors.primary,
              labelColor: AppColors.primary,
              unselectedLabelColor: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              tabs: [
                Tab(text: locale.tr('cat_residential')),
                Tab(text: locale.isBangla ? 'বাণিজ্যিক' : 'Commercial'),
                Tab(text: locale.isBangla ? 'সেচ ও কৃষি' : 'Irrigation'),
              ],
            ),

            // Tab Views
            Expanded(
              child: TabBarView(
                children: [
                  _buildResidentialView(context, residential, locale, isDark),
                  _buildCommercialView(context, commercial, locale, isDark),
                  _buildIrrigationView(context, irrigation, locale, isDark),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Top Government Source Card
  Widget _buildTopSourceCard(BuildContext context, AppLocaleController locale, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? const Color(0xFF3B82F6).withAlpha(80) : const Color(0xFFBFDBFE), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: AppColors.primary.withAlpha(25), shape: BoxShape.circle),
                child: const Icon(Icons.account_balance_rounded, color: AppColors.primary, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      locale.isBangla ? 'রেটের সরকারি উৎস' : 'Official rate sources',
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                    ),
                    Text(
                      locale.isBangla ? 'বিদ্যুৎ বিভাগ ও বিইআরসি (BERC)' : 'Power Division & BERC, Bangladesh',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.primary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            locale.isBangla
                ? 'এই অ্যাপের রেটগুলো সরকার ও বিইআরসির প্রকাশ করা তথ্য থেকে নেওয়া। অ্যাপটি স্বাধীনভাবে বানানো, সরকারি নয়।'
                : 'Rates are taken from published government and BERC notices. This is an independent app.',
            style: TextStyle(
              fontSize: 11.5,
              height: 1.4,
              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: () => UrlLauncherHelper.openPowerDivision(context),
                  icon: const Icon(Icons.open_in_new_rounded, size: 15),
                  label: Text(
                    locale.isBangla ? 'বিদ্যুৎ বিভাগ' : 'Power Division',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                  ),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => UrlLauncherHelper.openBercNotices(context),
                  icon: const Icon(Icons.list_alt_rounded, size: 15),
                  label: Text(
                    locale.isBangla ? 'বিইআরসি পোর্টাল' : 'BERC Portal',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResidentialView(BuildContext context, TariffPlan plan, AppLocaleController locale, bool isDark) {
    final slabColors = [
      AppColors.tierFirst,
      AppColors.tierSecond,
      AppColors.tierThird,
      AppColors.tierFourth,
      AppColors.tierFifth,
      AppColors.tierSixth,
    ];

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      children: [
        // Category Header & Source Information
        _buildPlanHeader(
          context: context,
          title: locale.isBangla ? plan.nameBn : plan.name,
          categoryBadge: 'LT-A',
          source: locale.isBangla ? plan.sourceLabelBn : plan.sourceLabel,
          locale: locale,
          isDark: isDark,
        ),
        const SizedBox(height: 16),

        // Lifeline Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF064E3B).withAlpha(40) : const Color(0xFFECFDF5),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: isDark ? AppColors.success.withAlpha(80) : const Color(0xFFA7F3D0), width: 1.2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.verified_rounded, color: AppColors.success, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      locale.isBangla ? 'লাইফলাইন রেট (০–৫০ ইউনিট)' : 'Lifeline rate (0–50 units)',
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.success),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${locale.formatRate(plan.lifelineSlab?.rate ?? 0)} / ${locale.tr("units")}',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.success),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                locale.isBangla
                    ? 'মাসে ৫০ ইউনিট বা তার কম খরচ হলে পুরো বিলই প্রতি ইউনিট ${locale.formatRate(plan.lifelineSlab?.rate ?? 0)} রেটে হবে।'
                    : 'If monthly consumption is 50 units or fewer, total usage is calculated at ${locale.formatRate(plan.lifelineSlab?.rate ?? 0)} per unit.',
                style: TextStyle(
                  fontSize: 12,
                  height: 1.45,
                  color: isDark ? const Color(0xFFA7F3D0) : const Color(0xFF065F46),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Regular Slabs Table
        Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        locale.isBangla ? 'সাধারণ ধাপ (৫০ ইউনিটের বেশি হলে)' : 'Regular slabs (over 50 units)',
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      locale.isBangla ? 'ধাপে ধাপে' : 'Tiered',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              ...List.generate(plan.energyRates.length, (index) {
                final slab = plan.energyRates[index];
                final color = slabColors[index % slabColors.length];
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: index.isOdd
                        ? (isDark ? Colors.white.withAlpha(5) : const Color(0xFFF8FAFC))
                        : Colors.transparent,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '${locale.formatDigits(slab.label)} ${locale.tr("units")}',
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                      ),
                      Text(
                        '${locale.formatRate(slab.rate)} / ${locale.tr("units")}',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: color),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 14),

        _buildFixedChargesCard(locale, isDark, demandRate: 42.0),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildCommercialView(BuildContext context, TariffPlan plan, AppLocaleController locale, bool isDark) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      children: [
        _buildPlanHeader(
          context: context,
          title: locale.isBangla ? plan.nameBn : plan.name,
          categoryBadge: 'LT-E',
          source: locale.isBangla ? plan.sourceLabelBn : plan.sourceLabel,
          locale: locale,
          isDark: isDark,
        ),
        const SizedBox(height: 16),

        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                locale.isBangla ? 'বাণিজ্যিক একই রেট (ফ্ল্যাট)' : 'Flat commercial rate',
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(locale.isBangla ? 'প্রতি ইউনিট' : 'Flat energy rate'),
                  Text(
                    '${locale.formatRate(plan.timeOfUseRules?.flatRate ?? plan.energyRates.first.rate)} / ${locale.tr("units")}',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.primary),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                locale.isBangla ? 'সময় অনুযায়ী রেট (পিক / অফ-পিক)' : 'Time-of-day rates',
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        locale.isBangla ? 'অফ-পিক (রাত ১১টা – বিকাল ৫টা)' : 'Off-Peak (11 PM – 5 PM)',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      Text(
                        locale.isBangla ? 'দিনের ১৮ ঘণ্টা, কম রেট' : '18-hour lower rate',
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    locale.formatRate(plan.timeOfUseRules?.offPeakRate ?? 0),
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.success),
                  ),
                ],
              ),
              const Divider(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        locale.isBangla ? 'পিক (বিকাল ৫টা – রাত ১১টা)' : 'Peak (5 PM – 11 PM)',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      Text(
                        locale.isBangla ? 'চাহিদা বেশি থাকে বলে ৬ ঘণ্টা বেশি রেট' : '6-hour peak demand rate',
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    locale.formatRate(plan.timeOfUseRules?.peakRate ?? 0),
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.warning),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        _buildFixedChargesCard(locale, isDark, demandRate: 90.0),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildIrrigationView(BuildContext context, TariffPlan plan, AppLocaleController locale, bool isDark) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      children: [
        _buildPlanHeader(
          context: context,
          title: locale.isBangla ? plan.nameBn : plan.name,
          categoryBadge: 'LT-B',
          source: locale.isBangla ? plan.sourceLabelBn : plan.sourceLabel,
          locale: locale,
          isDark: isDark,
        ),
        const SizedBox(height: 16),

        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF064E3B).withAlpha(50) : const Color(0xFFD1FAE5),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: isDark ? const Color(0xFF059669) : const Color(0xFFA7F3D0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.eco_rounded, color: Color(0xFF059669), size: 22),
                      const SizedBox(width: 8),
                      Text(
                        locale.isBangla ? 'কৃষি ও সেচ পাম্পের রেট' : 'Farm pump rate',
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF065F46)),
                      ),
                    ],
                  ),
                  Text(
                    '${locale.formatRate(plan.energyRates.first.rate)} / ${locale.tr("units")}',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF065F46)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                locale.isBangla
                    ? 'বিইআরসির আদেশ অনুযায়ী কৃষিকাজ ও সেচ পাম্পের জন্য কম দামের রেট।'
                    : 'Subsidized electricity tariff under BERC published orders to support agricultural pumping.',
                style: const TextStyle(fontSize: 12, height: 1.45, color: Color(0xFF047857)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        _buildFixedChargesCard(locale, isDark, demandRate: 42.0),
        const SizedBox(height: 24),
      ],
    );
  }

  /// Section 7: Source text & transparency card under each category
  Widget _buildPlanHeader({
    required BuildContext context,
    required String title,
    required String categoryBadge,
    required String source,
    required AppLocaleController locale,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(8)),
                child: Text(
                  categoryBadge,
                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: AppColors.successContainer, borderRadius: BorderRadius.circular(8)),
                child: Text(
                  locale.isBangla ? 'জুন ২০২৬ থেকে' : 'From June 2026',
                  style: const TextStyle(
                    color: AppColors.onSuccessContainer,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(
            source,
            style: TextStyle(fontSize: 11, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
          ),
          const SizedBox(height: 10),
          const Divider(height: 1),
          const SizedBox(height: 10),

          // Detailed source metadata
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.verified_outlined, size: 14, color: AppColors.primary),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      locale.isBangla
                          ? 'উৎস: বাংলাদেশ এনার্জি রেগুলেটরি কমিশন (BERC)'
                          : 'Source: Bangladesh Energy Regulatory Commission (BERC)',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                    ),
                    Text(
                      locale.isBangla
                          ? 'জুন ২০২৬ এর বিল থেকে চালু · ৪ জুন ২০২৬ এর গেজেটের সাথে মিলিয়ে দেখা'
                          : 'Effective: June 2026 billing cycle · Verified: 4 June 2026',
                      style: TextStyle(
                        fontSize: 10.5,
                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: () => UrlLauncherHelper.openBercNotices(context),
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  child: Row(
                    children: [
                      Text(
                        locale.isBangla ? 'মিলিয়ে দেখুন' : 'Verify',
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primary),
                      ),
                      const SizedBox(width: 2),
                      const Icon(Icons.open_in_new_rounded, size: 12, color: AppColors.primary),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFixedChargesCard(AppLocaleController locale, bool isDark, {required double demandRate}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            locale.isBangla ? 'অন্যান্য চার্জ ও ভ্যাট' : 'Other charges & VAT',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          _chargeRow(
            locale.isBangla ? 'ডিমান্ড চার্জ (প্রতি kW)' : 'Demand charge (per kW)',
            '${locale.formatRate(demandRate)} / ${locale.isBangla ? 'মাস' : 'month'}',
          ),
          const Divider(height: 16),
          _chargeRow(
            locale.isBangla ? 'মিটার ভাড়া (সিঙ্গেল ফেজ)' : 'Meter rent (single phase)',
            '${locale.formatRate(40)} / ${locale.isBangla ? 'মাস' : 'month'}',
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              locale.isBangla
                  ? 'পল্লী বিদ্যুতের পোস্টপেইড মিটারে ${locale.formatRate(10)}, থ্রি ফেজে ${locale.formatRate(250)}'
                  : 'Palli Bidyut postpaid meter: ${locale.formatRate(10)} · three phase: ${locale.formatRate(250)}',
              style: TextStyle(
                fontSize: 12,
                height: 1.4,
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              ),
            ),
          ),
          const Divider(height: 16),
          _chargeRow(locale.isBangla ? 'ভ্যাট' : 'VAT', locale.formatDigits('5%')),
        ],
      ),
    );
  }

  Widget _chargeRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Text(label)),
        const SizedBox(width: 12),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
      ],
    );
  }
}
