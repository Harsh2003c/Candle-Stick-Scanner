part of 'gap_up_down_bloc.dart';

sealed class GapUpDownEvent extends Equatable {
  const GapUpDownEvent();
}

class FetchGapUpDownListEvent extends GapUpDownEvent {
  final String exchangeCode;

  const FetchGapUpDownListEvent({required this.exchangeCode});

  @override
  List<Object?> get props => throw UnimplementedError();
}

class SearchGapEvent extends GapUpDownEvent {
  final int tabIndex;
  final String filter;

  const SearchGapEvent({
    required this.filter,
    required this.tabIndex,
  });

  @override
  List<Object?> get props => [];
}