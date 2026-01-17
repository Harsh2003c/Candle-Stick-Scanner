part of 'top_gainer_loser_bloc.dart';

sealed class TopGainerLoserEvent extends Equatable {
  const TopGainerLoserEvent();
}

class FetchGainerLoserListEvent extends TopGainerLoserEvent {
  final String exchangeCode;

  const FetchGainerLoserListEvent({required this.exchangeCode});

  @override
  List<Object?> get props => throw UnimplementedError();
}

class SearchGainerLoserEvent extends TopGainerLoserEvent {
  final int tabIndex;
  final String filter;

  const SearchGainerLoserEvent({
    required this.filter,
    required this.tabIndex,
  });

  @override
  List<Object?> get props => [];
}