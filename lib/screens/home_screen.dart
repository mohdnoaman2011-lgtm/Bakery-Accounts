import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../core/formatters.dart';
import '../core/theme.dart';
import '../state/app_scope.dart';
import '../widgets/app_card.dart';
import '../widgets/page_header.dart';
import '../widgets/stat_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final data = AppScope.of(context);

    return SafeArea(
      child: Column(
        children: [
          const PageHeader(title: 'إدارة حسابات الأفران'),
          Expanded(
            child: ListView(
              padding: kPagePadding,
              children: [
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.4,
                  children: [
                    StatCard(
                      label: 'عدد المستفيدين',
                      value: '${data.beneficiaries.length}',
                      unit: 'مستفيد',
                    ),
                    StatCard(
                      label: 'إجمالي المنصرف',
                      value: formatMoney(data.totalExpenses),
                      unit: currencySymbol,
                    ),
                    StatCard(
                      label: 'إجمالي التحويلات',
                      value: formatMoney(data.totalTransfers),
                      unit: currencySymbol,
                    ),
                    StatCard(
                      label: 'الإجمالي',
                      value: formatMoney(data.grandTotal),
                      unit: currencySymbol,
                      highlighted: true,
                    ),
                  ],
                ),
                kGap,
                _BeneficiariesCard(names: data.beneficiaries),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BeneficiariesCard extends StatelessWidget {
  const _BeneficiariesCard({required this.names});

  final List<String> names;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('المستفيدون',
                  style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
              Text('${names.length} أسماء',
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.secondary,
                    fontWeight: FontWeight.w600,
                  )),
            ],
          ),
          for (final name in names)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor: AppColors.wheat,
                foregroundColor: AppColors.wheatDark,
                child: Text(name[0], style: const TextStyle(fontWeight: FontWeight.w800)),
              ),
              title: Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
        ],
      ),
    );
  }
}
