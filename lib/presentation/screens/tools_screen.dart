import 'package:flutter/material.dart';
import '../../core/localization/app_locale.dart';
import '../widgets/ui/app_ui.dart';
import 'appliance_screen.dart';
import 'disclaimer_screen.dart';
import 'prepaid_recharge_screen.dart';
import 'tariff_details_screen.dart';

/// Tools tab: prepaid recharge, appliance usage, the BERC tariff chart.
class ToolsScreen extends StatelessWidget {
  const ToolsScreen({super.key});

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocaleScope.of(context);
    final bn = locale.isBangla;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          AppLargeTitleBar(title: locale.tr('tab_tools')),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            sliver: SliverList.list(
              children: [
                AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      AppListRow(
                        icon: Icons.credit_card_rounded,
                        title: locale.tr('prepaid_recharge_tool'),
                        subtitle: locale.tr('prepaid_recharge_prompt'),
                        onTap: () => _open(context, const PrepaidRechargeScreen()),
                      ),
                      const AppRowDivider(),
                      AppListRow(
                        icon: Icons.devices_other_rounded,
                        title: locale.tr('appliances_title'),
                        subtitle: bn ? 'ফ্যান, ফ্রিজ, এসি ও লাইট মাসে কত ইউনিট খরচ করে' : 'How many units your fan, fridge, AC and lights use',
                        onTap: () => _open(context, const ApplianceScreen()),
                      ),
                      const AppRowDivider(),
                      AppListRow(
                        icon: Icons.table_chart_outlined,
                        title: bn ? 'বিদ্যুতের রেট তালিকা' : 'Electricity rate chart',
                        subtitle: bn ? 'সব সংযোগ ও ধাপের রেট, বিইআরসি অনুযায়ী' : 'Every BERC slab and connection rate',
                        onTap: () => _open(context, const TariffDetailsScreen()),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: AppListRow(
                    icon: Icons.verified_outlined,
                    title: bn ? 'রেট কোথা থেকে নেওয়া' : 'Where the rates come from',
                    subtitle: bn ? 'বিইআরসির সরকারি বিজ্ঞপ্তি ও দায়মুক্তি' : 'BERC official notices and disclaimer',
                    onTap: () => _open(context, const DisclaimerScreen()),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
