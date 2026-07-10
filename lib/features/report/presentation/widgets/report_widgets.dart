import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:kharjam/core/constants/app_colors.dart';
import 'package:kharjam/core/constants/app_strings.dart';
import 'package:kharjam/core/utils/date_utils.dart';
import 'package:kharjam/features/report/domain/entities/category_summary_entity.dart';
import 'package:kharjam/features/report/domain/entities/daily_expense_entity.dart';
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
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(
          child: Text(AppStrings.noData, style: TextStyle(color: AppColors.mutedForeground)),
        ),
      );
    }

    return Column(
      children: [
        SizedBox(
          height: 220,
          child: Stack(
            alignment: Alignment.center,
            children: [
              PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 60,
                  sections: data.map((item) {
                    return PieChartSectionData(
                      value: item.amount,
                      color: item.category.color,
                      radius: 90,
                      showTitle: false,
                    );
                  }).toList(),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    AppStrings.total,
                    style: TextStyle(fontSize: 11, color: AppColors.mutedForeground),
                  ),
                  Text(
                    JalaliUtils.formatToman(total),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  const Text(
                    AppStrings.toman,
                    style: TextStyle(fontSize: 10, color: AppColors.mutedForeground),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ...data.map((item) {
          final pct = total > 0 ? (item.amount / total) * 100 : 0;
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: item.category.color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${item.category.icon} ${item.category.name}',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  '${JalaliUtils.toPersianDigits(pct.toStringAsFixed(0))}٪',
                  style: const TextStyle(color: AppColors.mutedForeground, fontSize: 13),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 90,
                  child: Text(
                    JalaliUtils.formatToman(item.amount),
                    textAlign: TextAlign.left,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

class ExpenseLineChart extends StatelessWidget {
  const ExpenseLineChart({super.key, required this.data});

  final List<DailyExpenseEntity> data;

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const SizedBox(
        height: 200,
        child: Center(
          child: Text(AppStrings.noData, style: TextStyle(color: AppColors.mutedForeground)),
        ),
      );
    }

    final spots = <FlSpot>[];
    for (var i = 0; i < data.length; i++) {
      spots.add(FlSpot(i.toDouble(), data[i].amount));
    }

    final maxY = data.map((e) => e.amount).fold(0.0, (a, b) => a > b ? a : b);

    return SizedBox(
      height: 210,
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: maxY > 0 ? maxY / 4 : 1,
            getDrawingHorizontalLine: (_) => const FlLine(
              color: AppColors.border,
              strokeWidth: 1,
              dashArray: [4, 4],
            ),
          ),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                getTitlesWidget: (value, meta) {
                  if (value == 0) return const SizedBox.shrink();
                  return Text(
                    '${JalaliUtils.toPersianDigits((value / 1000).round())}k',
                    style: const TextStyle(fontSize: 10, color: AppColors.mutedForeground),
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                interval: (data.length / 4).clamp(1, 7).toDouble(),
                getTitlesWidget: (value, meta) {
                  final i = value.toInt();
                  if (i < 0 || i >= data.length) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      data[i].label,
                      style: const TextStyle(fontSize: 10, color: AppColors.mutedForeground),
                    ),
                  );
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          minY: 0,
          maxY: maxY * 1.2 + 1,
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: AppColors.primary,
              barWidth: 2.5,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.primary.withValues(alpha: 0.35),
                    AppColors.primary.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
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
