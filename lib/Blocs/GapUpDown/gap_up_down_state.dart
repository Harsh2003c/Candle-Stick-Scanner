part of 'gap_up_down_bloc.dart';

sealed class GapUpDownState extends Equatable {
  const GapUpDownState();
}

final class GapUpDownInitial extends GapUpDownState {
  @override
  List<Object> get props => [];
}

class FetchGapUpDownListLoadingState extends GapUpDownState {
  @override
  List<Object?> get props => [];
}

class FetchGapUpDownListCompleteState extends GapUpDownState {
  final List<GapData> originalGapUpList;
  final List<GapData> originalGapDownList;
  final List<GapData> displayGapUpList;
  final List<GapData> displayGapDownList;

  const FetchGapUpDownListCompleteState({
    required this.originalGapUpList,
    required this.originalGapDownList,
    required this.displayGapUpList,
    required this.displayGapDownList,
  });

  FetchGapUpDownListCompleteState copyWith({
    List<GapData>? originalGapUpList,
    List<GapData>? originalGapDownList,
    List<GapData>? displayGapUpList,
    List<GapData>? displayGapDownList,
  }) {
    return FetchGapUpDownListCompleteState(
      originalGapUpList: originalGapUpList ?? this.originalGapUpList,
      originalGapDownList: originalGapDownList ?? this.originalGapDownList,
      displayGapUpList: displayGapUpList ?? this.displayGapUpList,
      displayGapDownList: displayGapDownList ?? this.displayGapDownList,
    );
  }

  @override
  List<Object?> get props => [
    originalGapUpList,
    originalGapDownList,
    displayGapUpList,
    displayGapDownList,
  ];
}

class FetchGapUpDownListErrorState extends GapUpDownState {
  final String error;

  const FetchGapUpDownListErrorState({required this.error});

  @override
  List<Object> get props => [error];
}
