import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../core/formatters.dart';
import '../core/theme.dart';
import '../widgets/app_card.dart';
import '../widgets/page_header.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notifications = true;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          const PageHeader(title: 'الإعدادات'),
          Expanded(
            child: ListView(
              padding: kPagePadding,
              children: [
                const _Group(title: 'عام', tiles: [
                  _Tile(icon: Icons.bakery_dining_outlined, title: 'اسم الفرن', value: '[اسم الفرن]'),
                  _Tile(icon: Icons.payments_outlined, title: 'العملة', value: currencySymbol),
                  _Tile(icon: Icons.language, title: 'اللغة', value: 'العربية'),
                ]),
                kGap,
                const _Group(title: 'إدارة', tiles: [
                  _Tile(icon: Icons.groups_outlined, title: 'المستفيدون'),
                  _Tile(icon: Icons.account_balance_outlined, title: 'البنوك'),
                ]),
                kGap,
                _Group(title: 'التقارير والنسخ', tiles: [
                  const _Tile(icon: Icons.picture_as_pdf_outlined, title: 'تصدير PDF'),
                  const _Tile(icon: Icons.backup_outlined, title: 'نسخة احتياطية'),
                  _Tile(
                    icon: Icons.notifications_outlined,
                    title: 'الإشعارات',
                    trailing: Switch(
                      value: _notifications,
                      onChanged: (v) => setState(() => _notifications = v),
                    ),
                  ),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.title, required this.tiles});

  final String title;
  final List<_Tile> tiles;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            title,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: AppColors.muted,
                  fontWeight: FontWeight.w800,
                ),
          ),
        ),
        const SizedBox(height: 8),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Column(
            children: [
              for (var i = 0; i < tiles.length; i++) ...[
                if (i > 0) const Divider(height: 1, color: AppColors.divider),
                tiles[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.title, this.value, this.trailing});

  final IconData icon;
  final String title;
  final String? value;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppColors.wheat,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 20, color: AppColors.wheatDark),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      trailing: trailing ??
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (value != null)
                Text(value!, style: const TextStyle(color: AppColors.muted)),
              const Icon(Icons.chevron_left, color: AppColors.muted),
            ],
          ),
    );
  }
}
