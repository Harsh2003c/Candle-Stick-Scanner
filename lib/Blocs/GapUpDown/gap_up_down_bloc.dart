import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:css_flutter/Api/ResponseModels/GapUpDown/GapUpDownResponseModels.dart';
import 'package:css_flutter/Repositories/GapUpDown/GapUpDownRepo.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';
import 'package:equatable/equatable.dart';

part 'gap_up_down_event.dart';
part 'gap_up_down_state.dart';

class GapUpDownBloc extends Bloc<GapUpDownEvent, GapUpDownState> {

  final _gapUpDownRepo = getIt.get<GapUpDownRepo>();

  GapUpDownBloc() : super(GapUpDownInitial()) {
    on<FetchGapUpDownListEvent>(fetchGainerLoserListEvent);
    on<SearchGapEvent>(searchSymbolEvent);
  }

  FutureOr<void> fetchGainerLoserListEvent(FetchGapUpDownListEvent event, Emitter<GapUpDownState> emit) async {
    try {
      emit(FetchGapUpDownListLoadingState());
      Either<String, GapUpDownData> response = await _gapUpDownRepo.fetchGapUpDownList(exchangeCode: event.exchangeCode);
      response.fold(
        (error) {
          emit(FetchGapUpDownListErrorState(error: error));
          return;
        },
        (gapUpDownData) {
          emit(FetchGapUpDownListCompleteState(
           originalGapUpList: gapUpDownData.gapUpList ?? [],
           originalGapDownList: gapUpDownData.gapDownList ?? [],
           displayGapUpList: gapUpDownData.gapUpList ?? [],
           displayGapDownList: gapUpDownData.gapDownList ?? []
          ));
        },
      );
    } catch (e) {
      emit(FetchGapUpDownListErrorState(error: e.toString()));
    }
  }

  FutureOr<void> searchSymbolEvent(SearchGapEvent event, Emitter<GapUpDownState> emit) async {
    try {
      if (state is FetchGapUpDownListCompleteState) {
        final currentState = state as FetchGapUpDownListCompleteState;

        if (event.tabIndex == 0) {
          final originalList = currentState.originalGapUpList;

          final filteredList = originalList.where((symbol) {
            return (symbol.instrumentName ?? '').toLowerCase().contains(event.filter.toLowerCase()) ||
                (symbol.companyName ?? '').toLowerCase().contains(event.filter.toLowerCase());
          }).toList();

          emit(currentState.copyWith(displayGapUpList: filteredList));
        } else {
          final originalList = currentState.originalGapDownList;

          final filteredList = originalList.where((symbol) {
            return (symbol.instrumentName ?? '').toLowerCase().contains(event.filter.toLowerCase()) ||
                (symbol.companyName ?? '').toLowerCase().contains(event.filter.toLowerCase());
          }).toList();

          emit(currentState.copyWith(displayGapDownList: filteredList));
        }
      }
    } catch (e) {
      emit(FetchGapUpDownListErrorState(error: e.toString()));
    }
  }

}
