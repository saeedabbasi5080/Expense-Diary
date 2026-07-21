import 'package:flutter_riverpod/flutter_riverpod.dart';

enum ReportRange { today, week, month, year, custom }

enum ReportViewKind { expense, income, balance }

class ReportFilterState {
  const ReportFilterState({
    this.range = ReportRange.month,
    this.viewKind = ReportViewKind.expense,
    this.customStart,
    this.customEnd,
  });

  final ReportRange range;
  final ReportViewKind viewKind;
  final DateTime? customStart;
  final DateTime? customEnd;

  ReportFilterState copyWith({
    ReportRange? range,
    ReportViewKind? viewKind,
    DateTime? customStart,
    DateTime? customEnd,
  }) {
    return ReportFilterState(
      range: range ?? this.range,
      viewKind: viewKind ?? this.viewKind,
      customStart: customStart ?? this.customStart,
      customEnd: customEnd ?? this.customEnd,
    );
  }
}

class ReportFilterNotifier extends StateNotifier<ReportFilterState> {
  ReportFilterNotifier() : super(const ReportFilterState());

  void setRange(ReportRange range) => state = state.copyWith(range: range);

  void setViewKind(ReportViewKind viewKind) =>
      state = state.copyWith(viewKind: viewKind);

  void setCustomRange(DateTime start, DateTime end) {
    state = state.copyWith(
      range: ReportRange.custom,
      customStart: start,
      customEnd: end,
    );
  }
}

final reportFilterProvider =
    StateNotifierProvider<ReportFilterNotifier, ReportFilterState>(
  (ref) => ReportFilterNotifier(),
);
