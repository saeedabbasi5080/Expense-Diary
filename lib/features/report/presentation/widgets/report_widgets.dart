import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:kharjam/core/constants/app_colors.dart';
import 'package:kharjam/core/constants/app_strings.dart';
import 'package:kharjam/core/utils/date_utils.dart';
import 'package:kharjam/core/utils/responsive_utils.dart';
import 'package:kharjam/features/report/domain/entities/category_summary_entity.dart';
import 'package:kharjam/features/report/presentation/providers/report_provider.dart';

class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.suffix,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? suffix;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: AppColors.mutedForeground),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.mutedForeground,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          if (suffix != null)
            Text(
              suffix!,
              style: const TextStyle(fontSize: 11, color: AppColors.mutedForeground),
            ),
        ],
      ),
    );
  }
}

class ExpensePieChart extends StatelessWidget {
  const ExpensePieChart({
    super.key,
    required this.data,
    required this.total,
  });

  final List<CategorySummaryEntity> data;
  final double total;

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: Responsive.scale(context, 32)),
        child: const Center(
          child: Text(
            AppStrings.noData,
            style: TextStyle(color: AppColors.mutedForeground),
          ),
        ),
      );
    }

    final chartSize = Responsive.scale(context, 200).clamp(160.0, 240.0);
    final centerRadius = chartSize * 0.32;
    final sectionRadius = chartSize * 0.42;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${AppStrings.total}: ',
                style: TextStyle(
                  fontSize: Responsive.fontSize(context, 13),
                  color: AppColors.mutedForeground,
                ),
              ),
              Text(
                JalaliUtils.formatToman(total),
                style: TextStyle(
                  fontSize: Responsive.fontSize(context, 20),
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                AppStrings.toman,
                style: TextStyle(
                  fontSize: Responsive.fontSize(context, 12),
                  color: AppColors.mutedForeground,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: Responsive.scale(context, 20)),
        SizedBox(
          height: chartSize,
          width: chartSize,
          child: Center(
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: centerRadius,
                sections: data.map((item) {
                  return PieChartSectionData(
                    value: item.amount,
                    color: item.category.color,
                    radius: sectionRadius,
                    showTitle: false,
                  );
                }).toList(),
              ),
            ),
          ),
        ),
        SizedBox(height: Responsive.scale(context, 24)),
        ...data.map((item) {
          final pct = total > 0 ? (item.amount / total) * 100 : 0;
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: item.category.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${item.category.icon} ${item.category.name}',
                    style: TextStyle(
                      fontSize: Responsive.fontSize(context, 13),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${JalaliUtils.toPersianDigits(pct.toStringAsFixed(0))}٪',
                      style: TextStyle(
                        color: AppColors.mutedForeground,
                        fontSize: Responsive.fontSize(context, 12),
                      ),
                    ),
                    Text(
                      JalaliUtils.formatToman(item.amount),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: Responsive.fontSize(context, 13),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

class DateRangeFilter extends StatelessWidget {
  const DateRangeFilter({
    super.key,
    required this.selected,
    required this.onSelect,
    required this.onCustomTap,
  });

  final ReportRange selected;
  final ValueChanged<ReportRange> onSelect;
  final VoidCallback onCustomTap;

  @override
  Widget build(BuildContext context) {
    final chips = [
      (ReportRange.today, AppStrings.today),
      (ReportRange.week, AppStrings.thisWeek),
      (ReportRange.month, AppStrings.thisMonth),
      (ReportRange.year, AppStrings.thisYear),
      (ReportRange.custom, AppStrings.customRange),
    ];

    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: chips.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final (key, label) = chips[index];
          final active = selected == key;
          return GestureDetector(
            onTap: () {
              if (key == ReportRange.custom) {
                onCustomTap();
              } else {
                onSelect(key);
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: active ? AppColors.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: active ? AppColors.primary : AppColors.border,
                  width: 2,
                ),
              ),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: active ? Colors.white : AppColors.foreground,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
