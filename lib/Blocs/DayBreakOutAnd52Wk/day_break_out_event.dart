part of 'day_break_out_bloc.dart';

sealed class DayBreakOutEvent extends Equatable {
  const DayBreakOutEvent();
}

class FetchDayBreakoutListEvent extends DayBreakOutEvent {
  final String exchangeCode;

  const FetchDayBreakoutListEvent({
    required this.exchangeCode
  });

  @override
  List<Object?> get props => [];
}

class UpdateTypeEvent extends DayBreakOutEvent {
  final bool isDayBreakOut;

  const UpdateTypeEvent({
    required this.isDayBreakOut,
  });

  @override
  List<Object?> get props => [];
}

class SearchBreakOutEvent extends DayBreakOutEvent {
  final int tabIndex;
  final String filter;

  const SearchBreakOutEvent({
    required this.filter,
    required this.tabIndex,
  });

  @override
  List<Object?> get props => [];
}

class FetchCandleDataEvent extends DayBreakOutEvent {
  final String exchangeCode;
  final String symbol;

  const FetchCandleDataEvent({
    required this.exchangeCode,
    required this.symbol,
  });

  @override
  List<Object?> get props => [exchangeCode, symbol];
}

class ChangeTimeFrameEvent extends DayBreakOutEvent {
  final int timeFrameIndex;

  const ChangeTimeFrameEvent({required this.timeFrameIndex});

  @override
  List<Object?> get props => [timeFrameIndex];
}