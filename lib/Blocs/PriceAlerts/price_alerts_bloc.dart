import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:css_flutter/Api/ResponseModels/ApiResponse.dart';
import 'package:css_flutter/Api/ResponseModels/PriceAlerts/PriceAlertsApiResponses.dart';
import 'package:css_flutter/Repositories/PriceAlert/PriceAlertRepo.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';
import 'package:equatable/equatable.dart';

part 'price_alerts_event.dart';
part 'price_alerts_state.dart';

class PriceAlertsBloc extends Bloc<PriceAlertsEvent, PriceAlertsState> {

  final _priceAlertsRepo = getIt.get<PriceAlertRepo>();

  PriceAlertsBloc() : super(PriceAlertsInitial()) {
    on<FetchPriceAlertListEvent>(fetchPriceAlertsEvent);
    on<FetchSymbolListEvent>(fetchSymbolsEvent);
    on<SearchSymbolEvent>(searchSymbolEvent);
    on<SelectSymbolEvent>(selectSymbolEvent);
    on<CreatePriceAlertEvent>(createPriceAlertEvent);
    on<AddPriceAlertInListEvent>(addPriceAlertInListEvent);
    on<DeletePriceAlertEvent>(deletePriceAlertEvent);
    on<RemovePriceAlertFromListEvent>(removePriceAlertInListEvent);
  }

  FutureOr<void> fetchPriceAlertsEvent(FetchPriceAlertListEvent event, Emitter<PriceAlertsState> emit) async {
    try {
      emit(FetchPriceAlertsLoadingState());
      Either<String, List<AlertListResponse>> response = await _priceAlertsRepo.fetchPriceAlertList(userId: event.userId);
      response.fold(
        (error) {
          // SharedWidgets.showSnackBar(messageText: error);
          emit(FetchPriceAlertsErrorState(error: error));
          return;
        },
        (priceAlertsList) {
          List<AlertListResponse> unTriggeredPriceAlertList = priceAlertsList.where((element) => (!(element.isTriggered ?? false))).toList();
          List<AlertListResponse> triggeredPriceAlertList = priceAlertsList.where((element) => (element.isTriggered ?? false)).toList();
          emit(FetchPriceAlertsCompleteState(
            unTriggeredPriceAlertList: unTriggeredPriceAlertList,
            triggeredPriceAlertList: triggeredPriceAlertList,
          ));
          },
      );
    } catch (e) {
      emit(FetchPriceAlertsErrorState(error: e.toString()));
    }
  }

  FutureOr<void> addPriceAlertInListEvent(AddPriceAlertInListEvent event, Emitter<PriceAlertsState> emit) async {
    if (state is FetchPriceAlertsErrorState) {
      emit(FetchPriceAlertsCompleteState(
        unTriggeredPriceAlertList: [],
        triggeredPriceAlertList: [],
      ));
    }
    if (state is FetchPriceAlertsCompleteState) {
      final currentState = state as FetchPriceAlertsCompleteState;

      if (event.alertData.isTriggered ?? false) {
        // clone the list
        final updatedList = List<AlertListResponse>.from(currentState.triggeredPriceAlertList);
        final index = updatedList.indexWhere((element) => element.id == event.alertData.id);

        if (index != -1) {
          updatedList[index] = event.alertData; // update
        } else {
          updatedList.insert(0, event.alertData); // insert
        }

        emit(currentState.copyWith(triggeredPriceAlertList: updatedList));
      } else {
        // clone the list
        final updatedList = List<AlertListResponse>.from(currentState.unTriggeredPriceAlertList);
        final index = updatedList.indexWhere((element) => element.id == event.alertData.id);

        if (index != -1) {
          updatedList[index] = event.alertData; // update
        } else {
          updatedList.insert(0, event.alertData); // insert
        }

        emit(currentState.copyWith(unTriggeredPriceAlertList: updatedList));
      }
    }
  }

  FutureOr<void> removePriceAlertInListEvent(RemovePriceAlertFromListEvent event, Emitter<PriceAlertsState> emit) async {
    if (state is FetchPriceAlertsCompleteState) {
      final currentState = state as FetchPriceAlertsCompleteState;

      if (event.alertData.isTriggered ?? false) {
        final updatedList = List<AlertListResponse>.from(currentState.triggeredPriceAlertList)
          ..removeWhere((element) => element.id == event.alertData.id);

        emit(currentState.copyWith(triggeredPriceAlertList: updatedList));
      } else {
        final updatedList = List<AlertListResponse>.from(currentState.unTriggeredPriceAlertList)
          ..removeWhere((element) => element.id == event.alertData.id);

        emit(currentState.copyWith(unTriggeredPriceAlertList: updatedList));
      }
    }
  }

  FutureOr<void> fetchSymbolsEvent(FetchSymbolListEvent event, Emitter<PriceAlertsState> emit) async {
    try {
      emit(FetchSymbolsLoadingState());
      if (Constant.symbolList.isNotEmpty) {
        emit(FetchSymbolsCompleteState(
          originalSymbolList: Constant.symbolList,
          filteredSymbolList: Constant.symbolList,
        ));
        return;
      }
      Either<String, List<SymbolListResponse>> response = await _priceAlertsRepo.fetchSymbolList(exchangeId: event.exchangeId);
      response.fold(
        (error) {
          // SharedWidgets.showSnackBar(messageText: error);
          emit(FetchSymbolsErrorState(error: error));
          return;
        },
        (symbolsList) {
          Constant.symbolList.clear();
          Constant.symbolList.addAll(symbolsList);
          emit(FetchSymbolsCompleteState(
            originalSymbolList: symbolsList,
            filteredSymbolList: symbolsList,
          ));
        },
      );
    } catch (e) {
      emit(FetchSymbolsErrorState(error: e.toString()));
    }
  }

  FutureOr<void> searchSymbolEvent(SearchSymbolEvent event, Emitter<PriceAlertsState> emit) async {
    try {
      if (state is FetchSymbolsCompleteState) {
        final currentState = state as FetchSymbolsCompleteState;

        final originalList = currentState.originalSymbolList;

        final filteredList = originalList.where((symbol) {
          return (symbol.tradingSymbol ?? '').toLowerCase().contains(event.filter.toLowerCase());
        }).toList();

        emit(currentState.copyWith(filteredSymbolList: filteredList));
      }
    } catch (e) {
      emit(FetchSymbolsErrorState(error: e.toString()));
    }
  }

  FutureOr<void> selectSymbolEvent(SelectSymbolEvent event, Emitter<PriceAlertsState> emit) async {
    if (state is FetchSymbolsCompleteState) {
      final currentState = state as FetchSymbolsCompleteState;
      emit(currentState.copyWith(selectedSymbolId: event.symbolId, isChangeSelectedSymbol: true));
    }
  }

  FutureOr<void> createPriceAlertEvent(CreatePriceAlertEvent event, Emitter<PriceAlertsState> emit) async {
    try {
      emit(CreatePriceAlertLoadingState());
      Either<String, AlertListResponse> response = await _priceAlertsRepo.createPriceAlert(reqData: event.reqData);
      response.fold(
        (error) {
          SharedWidgets.showSnackBar(messageText: error, isError: true);
          emit(CreatePriceAlertErrorState(error: error));
          return;
        },
        (priceAlertData) {
          emit(CreatePriceAlertCompleteState(alertData: priceAlertData));
        },
      );
    } catch (e) {
      emit(CreatePriceAlertErrorState(error: e.toString()));
    }
  }

  FutureOr<void> deletePriceAlertEvent(DeletePriceAlertEvent event, Emitter<PriceAlertsState> emit) async {
    try {
      emit(DeletePriceAlertLoadingState());
      Either<String, ApiResponse> response = await _priceAlertsRepo.deletePriceAlert(id: event.alertData.id ?? '');
      response.fold(
        (error) {
          SharedWidgets.showSnackBar(messageText: error, isError: true);
          emit(DeletePriceAlertErrorState(error: error));
          return;
        },
        (priceAlertData) {
          emit(DeletePriceAlertCompleteState(alertData: event.alertData));
        },
      );
    } catch (e) {
      emit(DeletePriceAlertErrorState(error: e.toString()));
    }
  }

}
