part of 'price_alerts_bloc.dart';

sealed class PriceAlertsState extends Equatable {
  const PriceAlertsState();
}

final class PriceAlertsInitial extends PriceAlertsState {
  @override
  List<Object> get props => [];
}

class FetchPriceAlertsLoadingState extends PriceAlertsState {
  @override
  List<Object?> get props => [];
}

class FetchPriceAlertsCompleteState extends PriceAlertsState {
  final List<AlertListResponse> unTriggeredPriceAlertList;
  final List<AlertListResponse> triggeredPriceAlertList;

  const FetchPriceAlertsCompleteState({
    required this.unTriggeredPriceAlertList,
    required this.triggeredPriceAlertList,
  });

  FetchPriceAlertsCompleteState copyWith({
    List<AlertListResponse>? unTriggeredPriceAlertList,
    List<AlertListResponse>? triggeredPriceAlertList,
  }) {
    return FetchPriceAlertsCompleteState(
      unTriggeredPriceAlertList: unTriggeredPriceAlertList ?? this.unTriggeredPriceAlertList,
      triggeredPriceAlertList: triggeredPriceAlertList ?? this.triggeredPriceAlertList,
    );
  }

  @override
  List<Object?> get props => [unTriggeredPriceAlertList, triggeredPriceAlertList];
}

class FetchPriceAlertsErrorState extends PriceAlertsState {
  final String error;

  const FetchPriceAlertsErrorState({required this.error});

  @override
  List<Object> get props => [error];
}


class FetchSymbolsLoadingState extends PriceAlertsState {
  @override
  List<Object?> get props => [];
}

class FetchSymbolsCompleteState extends PriceAlertsState {
  final List<SymbolListResponse> originalSymbolList;
  final List<SymbolListResponse> filteredSymbolList;
  final String selectedSymbolId;
  final bool isChangeSelectedSymbol;

  const FetchSymbolsCompleteState({
    required this.originalSymbolList,
    required this.filteredSymbolList,
    this.isChangeSelectedSymbol = false,
    this.selectedSymbolId = '',
  });

  FetchSymbolsCompleteState copyWith({
    List<SymbolListResponse>? originalSymbolList,
    List<SymbolListResponse>? filteredSymbolList,
    String? selectedSymbolId,
    bool? isChangeSelectedSymbol,
  }) {
    return FetchSymbolsCompleteState(
      originalSymbolList: originalSymbolList ?? this.originalSymbolList,
      filteredSymbolList: filteredSymbolList ?? this.filteredSymbolList,
      selectedSymbolId: selectedSymbolId ?? this.selectedSymbolId,
      isChangeSelectedSymbol: isChangeSelectedSymbol ?? this.isChangeSelectedSymbol,
    );
  }

  @override
  List<Object?> get props => [originalSymbolList, filteredSymbolList, selectedSymbolId];
}

class FetchSymbolsErrorState extends PriceAlertsState {
  final String error;

  const FetchSymbolsErrorState({required this.error});

  @override
  List<Object> get props => [error];
}


class CreatePriceAlertLoadingState extends PriceAlertsState {
  @override
  List<Object?> get props => [];
}

class CreatePriceAlertCompleteState extends PriceAlertsState {
  final AlertListResponse alertData;

  const CreatePriceAlertCompleteState({required this.alertData});

  @override
  List<Object?> get props => [];
}

class CreatePriceAlertErrorState extends PriceAlertsState {
  final String error;

  const CreatePriceAlertErrorState({required this.error});

  @override
  List<Object> get props => [error];
}

class DeletePriceAlertLoadingState extends PriceAlertsState {
  @override
  List<Object?> get props => [];
}

class DeletePriceAlertCompleteState extends PriceAlertsState {
  final AlertListResponse alertData;

  const DeletePriceAlertCompleteState({required this.alertData});

  @override
  List<Object?> get props => [];
}

class DeletePriceAlertErrorState extends PriceAlertsState {
  final String error;

  const DeletePriceAlertErrorState({required this.error});

  @override
  List<Object> get props => [error];
}
