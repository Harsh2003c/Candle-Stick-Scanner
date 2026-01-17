part of 'top_gainer_loser_bloc.dart';

sealed class TopGainerLoserState extends Equatable {
  const TopGainerLoserState();
}

final class TopGainerLoserInitial extends TopGainerLoserState {
  @override
  List<Object> get props => [];
}

class FetchGainerLoserListLoadingState extends TopGainerLoserState {
  List<Object?> get props => [];
}

class FetchGainerLoserListCompleteState extends TopGainerLoserState {
  final List<GainerLoserData> originalGainerList;
  final List<GainerLoserData> originalLoserList;
  final List<GainerLoserData> displayGainerList;
  final List<GainerLoserData> displayLoserList;

  const FetchGainerLoserListCompleteState({
    required this.originalGainerList,
    required this.originalLoserList,
    required this.displayGainerList,
    required this.displayLoserList,
  });

  FetchGainerLoserListCompleteState copyWith({
    List<GainerLoserData>? originalGainerList,
    List<GainerLoserData>? originalLoserList,
    List<GainerLoserData>? displayGainerList,
    List<GainerLoserData>? displayLoserList,
  }) {
    return FetchGainerLoserListCompleteState(
      originalGainerList: originalGainerList ?? this.originalGainerList,
      originalLoserList: originalLoserList ?? this.originalLoserList,
      displayGainerList: displayGainerList ?? this.displayGainerList,
      displayLoserList: displayLoserList ?? this.displayLoserList,
    );
  }

  @override
  List<Object?> get props => [
    originalGainerList,
    originalLoserList,
    displayGainerList,
    displayLoserList,
  ];
}

class FetchGainerLoserListErrorState extends TopGainerLoserState {
  final String error;

  FetchGainerLoserListErrorState({required this.error});

  List<Object> get props => [error];
}