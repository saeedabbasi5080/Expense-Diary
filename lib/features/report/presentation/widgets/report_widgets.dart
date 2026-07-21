import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:kharjam/core/constants/nav_icons.dart';
import 'package:kharjam/core/constants/app_strings.dart';
import 'package:kharjam/core/theme/app_ui_colors.dart';
import 'package:kharjam/core/utils/date_utils.dart';
import 'package:kharjam/core/utils/responsive_utils.dart';
import 'package:kharjam/features/report/domain/entities/balance_summary_entity.dart';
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
    final ui = context.ui;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ui.surface,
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
              Icon(icon, size: 16, color: ui.mutedForeground),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: ui.mutedForeground,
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
              style: TextStyle(fontSize: 11, color: ui.mutedForeground),
            ),
        ],
      ),
    );
  }
}

/// Donut chart + legend — based on fl_chart [PieChartSample1] layout:
/// chart on top (AspectRatio 1), indicators below (never beside).
class ExpenseCategoryReport extends StatefulWidget {
  const ExpenseCategoryReport({
    super.key,
    required this.data,
    required this.total,
    this.onCategoryTap,
    this.isIncome = false,
  });

  final List<CategorySummaryEntity> data;
  final double total;
  final ValueChanged<CategorySummaryEntity>? onCategoryTap;
  final bool isIncome;

  @override
  State<ExpenseCategoryReport> createState() => _ExpenseCategoryReportState();
}

class _ExpenseCategoryReportState extends State<ExpenseCategoryReport> {
  int _touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    if (widget.data.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: Responsive.scale(context, 32)),
        child: Center(
          child: Text(
            AppStrings.noData,
            style: TextStyle(color: ui.mutedForeground),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TotalBanner(total: widget.total, isIncome: widget.isIncome),
        SizedBox(height: Responsive.scale(context, 20)),
        AspectRatio(
          aspectRatio: 1,
          child: PieChart(
            PieChartData(
              pieTouchData: PieTouchData(
                touchCallback: (event, response) {
                  setState(() {
                    if (!event.isInterestedForInteractions ||
                        response == null ||
                        response.touchedSection == null) {
                      _touchedIndex = -1;
                      return;
                    }
                    final index =
                        response.touchedSection!.touchedSectionIndex;
                    _touchedIndex = index;
                    if (event is FlTapUpEvent && widget.onCategoryTap != null) {
                      widget.onCategoryTap!(widget.data[index]);
                    }
                  });
                },
              ),
              borderData: FlBorderData(show: false),
              sectionsSpace: 0,
              centerSpaceRadius: 42,
              startDegreeOffset: -90,
              sections: _buildSections(),
            ),
          ),
        ),
        SizedBox(height: Responsive.scale(context, 16)),
        if (widget.data.length <= 4)
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 16,
            runSpacing: 10,
            children: [
              for (var i = 0; i < widget.data.length; i++)
                _ChartLegendIndicator(
                  color: widget.data[i].category.color,
                  label:
                      '${widget.data[i].category.icon} ${widget.data[i].category.name}',
                  amount: JalaliUtils.formatToman(widget.data[i].amount),
                  percent: _percentLabel(i),
                  isActive: i == _touchedIndex,
                  compact: true,
                  onTap: widget.onCategoryTap == null
                      ? null
                      : () => widget.onCategoryTap!(widget.data[i]),
                ),
            ],
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: widget.data.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) => _ChartLegendIndicator(
              color: widget.data[index].category.color,
              label:
                  '${widget.data[index].category.icon} ${widget.data[index].category.name}',
              amount: JalaliUtils.formatToman(widget.data[index].amount),
              percent: _percentLabel(index),
              isActive: index == _touchedIndex,
              compact: false,
              onTap: widget.onCategoryTap == null
                  ? null
                  : () => widget.onCategoryTap!(widget.data[index]),
            ),
          ),
      ],
    );
  }

  String _percentLabel(int index) {
    if (widget.total <= 0) return '۰٪';
    final pct =
        (widget.data[index].amount / widget.total) * 100;
    return '${JalaliUtils.toPersianDigits(pct.toStringAsFixed(0))}٪';
  }

  List<PieChartSectionData> _buildSections() {
    return List.generate(widget.data.length, (index) {
      final item = widget.data[index];
      final isTouched = index == _touchedIndex;
      final pct = widget.total > 0 ? (item.amount / widget.total) * 100 : 0;
      final showLabel = pct >= 6;

      return PieChartSectionData(
        color: item.category.color,
        value: item.amount,
        title: showLabel
            ? '${JalaliUtils.toPersianDigits(pct.toStringAsFixed(0))}٪'
            : '',
        radius: isTouched ? 58 : 48,
        titleStyle: TextStyle(
          fontSize: isTouched ? 14 : 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          shadows: const [Shadow(color: Colors.black26, blurRadius: 2)],
        ),
        showTitle: showLabel,
      );
    });
  }
}

class _TotalBanner extends StatelessWidget {
  const _TotalBanner({required this.total, this.isIncome = false});

  final double total;
  final bool isIncome;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final accent = isIncome ? const Color(0xFF16A34A) : ui.primary;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: BoxDecoration(
        color: ui.background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            '${AppStrings.total}: ',
            style: TextStyle(
              fontSize: Responsive.fontSize(context, 14),
              color: ui.mutedForeground,
            ),
          ),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                JalaliUtils.formatToman(total),
                style: TextStyle(
                  fontSize: Responsive.fontSize(context, 22),
                  fontWeight: FontWeight.w800,
                  color: accent,
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          Text(
            AppStrings.toman,
            style: TextStyle(
              fontSize: Responsive.fontSize(context, 13),
              color: ui.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChartLegendIndicator extends StatelessWidget {
  const _ChartLegendIndicator({
    required this.color,
    required this.label,
    required this.amount,
    required this.percent,
    required this.isActive,
    required this.compact,
    this.onTap,
  });

  final Color color;
  final String label;
  final String amount;
  final String percent;
  final bool isActive;
  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final dotSize = isActive ? 14.0 : 12.0;
    final child = compact
        ? _buildCompact(context, dotSize)
        : _buildFull(context, dotSize);

    if (onTap == null) return child;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(compact ? 8 : 12),
        child: child,
      ),
    );
  }

  Widget _buildCompact(BuildContext context, double dotSize) {
    final ui = context.ui;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: dotSize,
            height: dotSize,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: Responsive.fontSize(context, 13),
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              color: isActive ? ui.foreground : ui.mutedForeground,
            ),
          ),
          const SizedBox(width: 4),
          Icon(
            NavIcons.forward,
            size: 16,
            color: isActive ? color : ui.mutedForeground,
          ),
        ],
      ),
    );
  }

  Widget _buildFull(BuildContext context, double dotSize) {
    final ui = context.ui;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isActive ? color.withValues(alpha: 0.1) : ui.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: dotSize,
            height: dotSize,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: Responsive.fontSize(context, 13),
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '$amount · $percent',
            style: TextStyle(
              fontSize: Responsive.fontSize(context, 12),
              color: ui.mutedForeground,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 4),
          Icon(
            NavIcons.forward,
            size: 18,
            color: isActive ? color : ui.mutedForeground,
          ),
        ],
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
    final ui = context.ui;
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
                color: active ? ui.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: active ? ui.primary : ui.border,
                  width: 2,
                ),
              ),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: active ? ui.onPrimary : ui.foreground,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class ReportViewKindFilter extends StatelessWidget {
  const ReportViewKindFilter({
    super.key,
    required this.selected,
    required this.onSelect,
  });

  final ReportViewKind selected;
  final ValueChanged<ReportViewKind> onSelect;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final chips = [
      (ReportViewKind.expense, AppStrings.reportExpenses),
      (ReportViewKind.income, AppStrings.reportIncomes),
      (ReportViewKind.balance, AppStrings.reportBalance),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: SegmentedButton<ReportViewKind>(
        segments: chips
            .map(
              (entry) => ButtonSegment(
                value: entry.$1,
                label: Text(entry.$2),
              ),
            )
            .toList(),
        selected: {selected},
        onSelectionChanged: (value) => onSelect(value.first),
        style: ButtonStyle(
          visualDensity: VisualDensity.compact,
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return ui.onPrimary;
            return ui.foreground;
          }),
        ),
      ),
    );
  }
}

class BalanceReportCard extends StatelessWidget {
  const BalanceReportCard({super.key, required this.summary});

  final BalanceSummaryEntity? summary;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    if (summary == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 32),
          child: Text(AppStrings.noData, style: TextStyle(color: ui.mutedForeground)),
        ),
      );
    }

    final s = summary!;
    final ratioPercent = (s.expenseRatio * 100).clamp(0, 100);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          AppStrings.balanceHint,
          style: TextStyle(fontSize: 13, color: ui.mutedForeground),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        _BalanceRow(
          label: AppStrings.monthIncome,
          value: JalaliUtils.formatToman(s.totalIncome),
          color: const Color(0xFF16A34A),
        ),
        const SizedBox(height: 12),
        _BalanceRow(
          label: AppStrings.monthExpense,
          value: JalaliUtils.formatToman(s.totalExpense),
          color: ui.danger,
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 16),
          child: Divider(height: 1),
        ),
        _BalanceRow(
          label: AppStrings.monthBalance,
          value: JalaliUtils.formatToman(s.balance),
          color: s.balance >= 0 ? ui.primary : ui.danger,
          large: true,
        ),
        const SizedBox(height: 20),
        Text(
          AppStrings.expenseShareOfIncome,
          style: TextStyle(fontSize: 12, color: ui.mutedForeground),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: s.totalIncome > 0 ? s.expenseRatio : 0,
            minHeight: 12,
            backgroundColor: ui.background,
            color: ui.danger,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '${JalaliUtils.toPersianDigits(ratioPercent.toStringAsFixed(0))}٪',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: ui.mutedForeground,
          ),
        ),
      ],
    );
  }
}

class _BalanceRow extends StatelessWidget {
  const _BalanceRow({
    required this.label,
    required this.value,
    required this.color,
    this.large = false,
  });

  final String label;
  final String value;
  final Color color;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: large ? 15 : 13,
            color: ui.mutedForeground,
          ),
        ),
        Row(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: large ? 22 : 16,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              AppStrings.toman,
              style: TextStyle(fontSize: 11, color: ui.mutedForeground),
            ),
          ],
        ),
      ],
    );
  }
}
