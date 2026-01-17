import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:css_flutter/Api/ResponseModels/TopGainerLoser/TopGainerLoseResponseModels.dart';
import 'package:css_flutter/Repositories/TopGainerLoser/TopGainerLoserRepo.dart';
import 'package:css_flutter/Utils/Either.dart';
import 'package:css_flutter/service_locator.dart';
import 'package:equatable/equatable.dart';

import '../../Utils/SharedWidgets.dart';

part 'top_gainer_loser_event.dart';
part 'top_gainer_loser_state.dart';

class TopGainerLoserBloc extends Bloc<TopGainerLoserEvent, TopGainerLoserState> {

  final _gainerLoserRepo = getIt.get<TopGainerLoserRepo>();

  TopGainerLoserBloc() : super(TopGainerLoserInitial()) {
    on<FetchGainerLoserListEvent>(fetchGainerLoserListEvent);
    on<SearchGainerLoserEvent>(searchSymbolEvent);
  }

  FutureOr<void> fetchGainerLoserListEvent(FetchGainerLoserListEvent event, Emitter<TopGainerLoserState> emit) async {
    try {
      emit(FetchGainerLoserListLoadingState());
      Either<String, TopGainerLoserData> response = await _gainerLoserRepo.fetchGainerLoserList(exchangeCode: event.exchangeCode);
      response.fold(
        (error) {
          emit(FetchGainerLoserListErrorState(error: error));
          return;
        },
        (gainerLoserData) {
          emit(FetchGainerLoserListCompleteState(
            originalGainerList: gainerLoserData.gainers ?? [],
            originalLoserList: gainerLoserData.losers ?? [],
            displayGainerList: gainerLoserData.gainers ?? [],
            displayLoserList: gainerLoserData.losers ?? [],
          ));
        },
      );
    } catch (e) {
      emit(FetchGainerLoserListErrorState(error: e.toString()));
    }
  }

  FutureOr<void> searchSymbolEvent(SearchGainerLoserEvent event, Emitter<TopGainerLoserState> emit) async {
    try {
      if (state is FetchGainerLoserListCompleteState) {
        final currentState = state as FetchGainerLoserListCompleteState;

        if (event.tabIndex == 0) {
          final originalList = currentState.originalGainerList;

          final filteredList = originalList.where((symbol) {
            return (symbol.instrumentName ?? '').toLowerCase().contains(event.filter.toLowerCase()) ||
                (symbol.companyName ?? '').toLowerCase().contains(event.filter.toLowerCase());
          }).toList();

          emit(currentState.copyWith(displayGainerList: filteredList));
        } else {
          final originalList = currentState.originalLoserList;

          final filteredList = originalList.where((symbol) {
            return (symbol.instrumentName ?? '').toLowerCase().contains(event.filter.toLowerCase()) ||
                (symbol.companyName ?? '').toLowerCase().contains(event.filter.toLowerCase());
          }).toList();

          emit(currentState.copyWith(displayLoserList: filteredList));
        }
      }
    } catch (e) {
      emit(FetchGainerLoserListErrorState(error: e.toString()));
    }
  }

}
