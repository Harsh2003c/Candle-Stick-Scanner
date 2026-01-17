import 'dart:async';
import 'dart:convert';

import 'package:bloc/bloc.dart';
import 'package:css_flutter/Api/ResponseModels/Pattern/PatternResponseModels.dart';
import 'package:css_flutter/Repositories/Pattern/PatternRepo.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';
import 'package:equatable/equatable.dart';

part 'pattern_event.dart';
part 'pattern_state.dart';

class PatternBloc extends Bloc<PatternEvent, PatternState> {

  final _patternRepo = getIt.get<PatternRepo>();

  int total = 0;
  int take = 20;
  int skip = 0;
  bool isFetchingPatterns = false;

  PatternBloc() : super(PatternInitial()) {
    on<FetchPatternStockListEvent>(fetchPatternStockListEvent);
  }

  FutureOr<void> fetchPatternStockListEvent(FetchPatternStockListEvent event, Emitter<PatternState> emit) async {
    try {
      if (skip == 0) emit(FetchPatternStockListLoadingState());
      isFetchingPatterns = true;
      await AppController.getPatternFilterList();
      List<Filters>? filters = [];
      for (var filter in Constant.patternFilterList) {
        Filters filtersData = Filters(
          instrumentId: filter.symbol.id,
          timeFrameIds: filter.timeFrame.map((e) => e.id ?? '').toList(),
        );
        filters.add(filtersData);
      }
      final reqData = PatternStockListReq(
        skip: 0,
        take: 20,
        patternId: event.patternId,
        filters: filters
      );
      printLog(tag: "reqData", msg: jsonEncode(reqData));
      Either<String, PatternListResponseData> response = await _patternRepo.fetchPatterStockList(reqData: reqData);
      response.fold(
        (error) {
          isFetchingPatterns = false;
          emit(FetchPatternStockListErrorState(error: error));
          return;
        },
        (patternList) {
          isFetchingPatterns = false;
          total = patternList.total ?? 0;
          if (skip == 0) {
            emit(FetchPatternStockListCompleteState(patternStockList: patternList.calles ?? []));
            skip = (patternList.calles ?? []).length;
          } else {
            if (state is FetchPatternStockListCompleteState) {
              final currentState = state as FetchPatternStockListCompleteState;
              List<PatternStockData> newPatternList = [...currentState.patternStockList, ...(patternList.calles ?? []),];
              skip = newPatternList.length;
              emit(currentState.copyWith(patternStockList: newPatternList));
            }
          }
        },
      );
    } catch (e) {
      emit(FetchPatternStockListErrorState(error: e.toString()));
    }
  }

}
