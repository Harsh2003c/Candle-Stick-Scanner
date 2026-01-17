import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:css_flutter/Api/ResponseModels/DayBreakOut/DayBreakOutResponseModels.dart';
import 'package:css_flutter/Repositories/DayBreakOutAnd52Wk/DayBreakOutRepo.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';
import 'package:equatable/equatable.dart';

part 'day_break_out_event.dart';
part 'day_break_out_state.dart';

class DayBreakOutBloc extends Bloc<DayBreakOutEvent, DayBreakOutState> {

  final _dayBreakoutRepo = getIt.get<DayBreakOutRepo>();

  List<BreakOutData> wkBreakoutHigherList = [];
  List<BreakOutData> wkBreakoutLowerList = [];
  List<BreakOutData> dayBreakoutHigherList = [];
  List<BreakOutData> dayBreakoutLowerList = [];

  DayBreakOutBloc() : super(DayBreakOutInitial()) {
    on<FetchDayBreakoutListEvent>(fetchDayBreakoutListEvent);
    on<SearchBreakOutEvent>(searchSymbolEvent);
    on<FetchCandleDataEvent>(fetchCandleDataEvent);
    on<ChangeTimeFrameEvent>(changeTimeFrameEvent);
    on<UpdateTypeEvent>(updateTypeEvent);
  }

  FutureOr<void> fetchDayBreakoutListEvent(FetchDayBreakoutListEvent event, Emitter<DayBreakOutState> emit) async {
    try {
      emit(FetchDayBreakoutListLoadingState());

      Either<String, DayBreakOutResponse> wkResponse = await _dayBreakoutRepo.fetchDayBreakoutList(
        // type: event.type,
        type: '52wk',
        exchangeCode: event.exchangeCode,
      );
      Either<String, DayBreakOutResponse> dayResponse = await _dayBreakoutRepo.fetchDayBreakoutList(
        // type: event.type,
        type: 'day',
        exchangeCode: event.exchangeCode,
      );

      wkResponse.fold(
        (error) {
          emit(FetchDayBreakoutListErrorState(error: error));
          return;
        },
        (wkBreakoutData) {

          wkBreakoutHigherList = wkBreakoutData.higherList ?? [];
          wkBreakoutLowerList = wkBreakoutData.lowerList ?? [];

          // emit(FetchDayBreakoutListCompleteState(
          //   dayBreakOutResponse: dayBreakoutData,
          //   originalHigherList: dayBreakoutData.higherList ?? [],
          //   originalLowerList: dayBreakoutData.lowerList ?? [],
          //   displayHigherList: dayBreakoutData.higherList ?? [],
          //   displayLowerList: dayBreakoutData.lowerList ?? [],
          // ));
        },
      );

      dayResponse.fold(
        (error) {
          emit(FetchDayBreakoutListErrorState(error: error));
          return;
        },
        (dayBreakoutData) {

          dayBreakoutHigherList = dayBreakoutData.higherList ?? [];
          dayBreakoutLowerList = dayBreakoutData.lowerList ?? [];

          // emit(FetchDayBreakoutListCompleteState(
          //   dayBreakOutResponse: dayBreakoutData,
          //   originalHigherList: dayBreakoutData.higherList ?? [],
          //   originalLowerList: dayBreakoutData.lowerList ?? [],
          //   displayHigherList: dayBreakoutData.higherList ?? [],
          //   displayLowerList: dayBreakoutData.lowerList ?? [],
          // ));
        },
      );

      emit(FetchDayBreakoutListCompleteState(
        originalHigherList: wkBreakoutHigherList,
        originalLowerList: wkBreakoutLowerList,
        displayHigherList: wkBreakoutHigherList,
        displayLowerList: wkBreakoutLowerList,
      ));

    } catch (e) {
      emit(FetchDayBreakoutListErrorState(error: e.toString()));
    }
  }

  FutureOr<void> updateTypeEvent(UpdateTypeEvent event, Emitter<DayBreakOutState> emit) async {
    try {
      if (state is FetchDayBreakoutListCompleteState) {
        if (event.isDayBreakOut) {
          emit(FetchDayBreakoutListCompleteState(
            originalHigherList: dayBreakoutHigherList,
            originalLowerList: dayBreakoutLowerList,
            displayHigherList: dayBreakoutHigherList,
            displayLowerList: dayBreakoutLowerList,
          ));
        } else {
          emit(FetchDayBreakoutListCompleteState(
            originalHigherList: wkBreakoutHigherList,
            originalLowerList: wkBreakoutLowerList,
            displayHigherList: wkBreakoutHigherList,
            displayLowerList: wkBreakoutLowerList,
          ));
        }
      }
    } catch (e) {
      printLog(tag: "updateTypeEvent", msg: "$e");
    }
  }

  FutureOr<void> searchSymbolEvent(SearchBreakOutEvent event, Emitter<DayBreakOutState> emit) async {
    try {
      if (state is FetchDayBreakoutListCompleteState) {
        final currentState = state as FetchDayBreakoutListCompleteState;

        if (event.tabIndex == 0) {
          final originalList = currentState.originalHigherList;

          final filteredList = originalList.where((symbol) {
            return (symbol.instrumentName ?? '').toLowerCase().contains(event.filter.toLowerCase()) ||
                (symbol.companyName ?? '').toLowerCase().contains(event.filter.toLowerCase());
          }).toList();

          emit(currentState.copyWith(displayHigherList: filteredList, isSearching: true));
        } else {
          final originalList = currentState.originalLowerList;

          final filteredList = originalList.where((symbol) {
            return (symbol.instrumentName ?? '').toLowerCase().contains(event.filter.toLowerCase()) ||
                (symbol.companyName ?? '').toLowerCase().contains(event.filter.toLowerCase());
          }).toList();

          emit(currentState.copyWith(displayLowerList: filteredList, isSearching: true));
        }
      }
    } catch (e) {
      emit(FetchDayBreakoutListErrorState(error: e.toString()));
    }
  }

  FutureOr<void> fetchCandleDataEvent(FetchCandleDataEvent event, Emitter<DayBreakOutState> emit) async {
    try {
      emit(FetchCandleDataLoadingState());
      Either<String, List<TimeFrameData>> response = await _dayBreakoutRepo.fetchCandleData(
        exchangeCode: event.exchangeCode,
        symbol: event.symbol,
      );
      response.fold(
        (error) {
          emit(FetchCandleDataErrorState(error: error));
          return;
        },
        (timeFrameData) {
          emit(FetchCandleDataCompleteState(
            timeFrameData: timeFrameData,
            selectedTimeFrameIndex: 0,
          ));
        },
      );
    } catch (e) {
      emit(FetchCandleDataErrorState(error: e.toString()));
    }
  }

  FutureOr<void> changeTimeFrameEvent(ChangeTimeFrameEvent event, Emitter<DayBreakOutState> emit) async {
    // printLog(tag: "state.runtimeType", msg: state.runtimeType.toString());
    if (state is FetchCandleDataCompleteState) {
      final currentState = state as FetchCandleDataCompleteState;
      emit(currentState.copyWith(selectedTimeFrameIndex: event.timeFrameIndex));
    }
  }

}
