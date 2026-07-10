import 'package:flutter_riverpod/flutter_riverpod.dart';

enum ReportRange { today, week, month, year, custom }

class ReportFilterState {
  const ReportFilterState({
    this.range = ReportRange.month,
    this.customStart,
    this.customEnd,
  });

  final ReportRange range;
  final DateTime? customStart;
  final DateTime? customEnd;

  ReportFilterState copyWith({
    ReportRange? range,
    DateTime? customStart,
    DateTime? customEnd,
  }) {
    return ReportFilterState(
      range: range ?? this.range,
      customStart: customStart ?? this.customStart,
      customEnd: customEnd ?? this.customEnd,
    );
  }
}

class ReportFilterNotifier extends StateNotifier<ReportFilterState> {
  ReportFilterNotifier() : super(const ReportFilterState());

  void setRange(ReportRange range) => state = state.copyWith(range: range);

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
