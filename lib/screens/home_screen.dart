import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../core/formatters.dart';
import '../core/theme.dart';
import '../state/app_controller.dart';
import '../state/app_scope.dart';
import '../widgets/beneficiary_tile.dart';
import '../widgets/page_header.dart';
import '../widgets/stat_card.dart';
import 'beneficiary_edit_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final data = AppScope.of(context);

    return SafeArea(
      child: Column(
        children: [
          PageHeader(title: data.displayName),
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
                  childAspectRatio: 1.9,
                  children: [
                    StatCard(
                      label: 'عدد المستفيدين',
                      value: '${data.beneficiaries.length}',
                    ),
                    StatCard(
                      label: 'إجمالي المنصرف',
                      value: formatMoney(data.totalExpenses),
                      unit: data.currency,
                    ),
                    StatCard(
                      label: 'إجمالي التحويلات',
                      value: formatMoney(data.totalTransfers),
                      unit: data.currency,
                    ),
                    StatCard(
                      label: 'الإجمالي',
                      value: formatMoney(data.grandTotal),
                      unit: data.currency,
                      highlighted: true,
                    ),
                  ],
                ),
                kGap,
                _BeneficiariesSection(data: data),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BeneficiariesSection extends StatelessWidget {
  const _BeneficiariesSection({required this.data});

  final AppController data;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final items = data.beneficiaries;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('المستفيدون',
                style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            Text('${items.length} أسماء',
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                )),
          ],
        ),
        const SizedBox(height: 12),
        if (items.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text('لا يوجد مستفيدون بعد. أضفهم من الإعدادات ← المستفيدون.'),
          ),
        for (var i = 0; i < items.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: BeneficiaryTile(
              rank: i + 1,
              name: items[i].name,
              remaining: data.remainingFor(items[i]),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => BeneficiaryEditScreen(name: items[i].name),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
