part of 'pattern_bloc.dart';

sealed class PatternEvent extends Equatable {
  const PatternEvent();
}

class FetchPatternStockListEvent extends PatternEvent {
  // final PatternStockListReq reqData;
  final String patternId;

  const FetchPatternStockListEvent({required this.patternId});

  @override
  List<Object?> get props => throw UnimplementedError();

}
