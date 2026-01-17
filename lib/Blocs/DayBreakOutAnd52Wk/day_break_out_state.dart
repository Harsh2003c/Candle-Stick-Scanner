part of 'day_break_out_bloc.dart';

sealed class DayBreakOutState extends Equatable {
  const DayBreakOutState();
}

final class DayBreakOutInitial extends DayBreakOutState {
  @override
  List<Object> get props => [];
}

class FetchDayBreakoutListLoadingState extends DayBreakOutState {
  @override
  List<Object?> get props => [];
}

class FetchDayBreakoutListCompleteState extends DayBreakOutState {
  // final DayBreakOutResponse dayBreakOutResponse;
  final List<BreakOutData> originalHigherList;
  final List<BreakOutData> originalLowerList;
  final List<BreakOutData> displayHigherList;
  final List<BreakOutData> displayLowerList;
  final bool isSearching;

  const FetchDayBreakoutListCompleteState({
    // required this.dayBreakOutResponse,
    required this.originalHigherList,
    required this.originalLowerList,
    required this.displayHigherList,
    required this.displayLowerList,
    this.isSearching = false,
  });

  FetchDayBreakoutListCompleteState copyWith({
    // DayBreakOutResponse? dayBreakOutResponse,
    List<BreakOutData>? originalHigherList,
    List<BreakOutData>? originalLowerList,
    List<BreakOutData>? displayHigherList,
    List<BreakOutData>? displayLowerList,
    bool? isSearching,
  }) {
    return FetchDayBreakoutListCompleteState(
      // dayBreakOutResponse: dayBreakOutResponse ?? this.dayBreakOutResponse,
      originalHigherList: originalHigherList ?? this.originalHigherList,
      originalLowerList: originalLowerList ?? this.originalLowerList,
      displayHigherList: displayHigherList ?? this.displayHigherList,
      displayLowerList: displayLowerList ?? this.displayLowerList,
      isSearching: isSearching ?? this.isSearching,
    );
  }

  @override
  List<Object?> get props => [
    // dayBreakOutResponse,
    originalHigherList,
    originalLowerList,
    displayHigherList,
    displayLowerList,
  ];
}

class FetchDayBreakoutListErrorState extends DayBreakOutState {
  final String error;

  const FetchDayBreakoutListErrorState({required this.error});

  @override
  List<Object> get props => [error];
}

class FetchCandleDataLoadingState extends DayBreakOutState {
  @override
  List<Object?> get props => [];
}

class FetchCandleDataCompleteState extends DayBreakOutState {
  final List<TimeFrameData> timeFrameData;
  final num selectedTimeFrameIndex;

  const FetchCandleDataCompleteState({
    required this.timeFrameData,
    required this.selectedTimeFrameIndex,
  });

  FetchCandleDataCompleteState copyWith({
    List<TimeFrameData>? timeFrameData,
    num? selectedTimeFrameIndex,
  }) {
    return FetchCandleDataCompleteState(
      timeFrameData: timeFrameData ?? this.timeFrameData,
      selectedTimeFrameIndex: selectedTimeFrameIndex ?? this.selectedTimeFrameIndex,
    );
  }

  @override
  List<Object?> get props => [timeFrameData, selectedTimeFrameIndex];
}

class FetchCandleDataErrorState extends DayBreakOutState {
  final String error;

  const FetchCandleDataErrorState({required this.error});

  @override
  List<Object> get props => [error];
}


