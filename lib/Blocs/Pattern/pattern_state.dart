part of 'pattern_bloc.dart';

sealed class PatternState extends Equatable {
  const PatternState();
}

final class PatternInitial extends PatternState {
  @override
  List<Object> get props => [];
}

class FetchPatternStockListLoadingState extends PatternState {
  @override
  List<Object?> get props => [];
}

class FetchPatternStockListCompleteState extends PatternState {
  final List<PatternStockData> patternStockList;

  const FetchPatternStockListCompleteState({
    required this.patternStockList,
  });

  FetchPatternStockListCompleteState copyWith({
    List<PatternStockData>? patternStockList,
  }) {
    return FetchPatternStockListCompleteState(
      patternStockList: patternStockList ?? this.patternStockList,
    );
  }

  @override
  List<Object?> get props => [
    patternStockList,
  ];
}

class FetchPatternStockListErrorState extends PatternState {
  final String error;

  const FetchPatternStockListErrorState({required this.error});

  @override
  List<Object> get props => [error];
}
