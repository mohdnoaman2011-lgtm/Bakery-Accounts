import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import 'app_card.dart';

/// بطاقة إحصائية: العنوان في الأعلى والقيمة الكبيرة في الأسفل.
class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.label,
    required this.value,
    this.unit,
    this.valueColor = AppColors.ink,
    this.highlighted = false,
  });

  final String label;
  final String value;
  final String? unit;
  final Color valueColor;

  /// بطاقة بخلفية خضراء ونص أبيض (للإجمالي).
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final labelColor = highlighted ? const Color(0xFFFFF1E3) : AppColors.muted;
    final numberColor = highlighted ? Colors.white : valueColor;

    return AppCard(
      padding: const EdgeInsets.all(14),
      color: highlighted ? AppColors.primary : Colors.white,
      borderColor: highlighted ? AppColors.primary : AppColors.border,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodyMedium?.copyWith(color: labelColor),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text.rich(
              TextSpan(
                text: value,
                style: textTheme.headlineMedium?.copyWith(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: numberColor,
                ),
                children: [
                  if (unit != null)
                    TextSpan(
                      text: ' $unit',
                      style: textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: labelColor,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
