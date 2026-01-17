part of 'price_alerts_bloc.dart';

sealed class PriceAlertsEvent extends Equatable {
  const PriceAlertsEvent();
}

class FetchPriceAlertListEvent extends PriceAlertsEvent {
  final String userId;

  const FetchPriceAlertListEvent({required this.userId});

  @override
  List<Object?> get props => [];
}


class FetchSymbolListEvent extends PriceAlertsEvent {
  final String exchangeId;

  const FetchSymbolListEvent({required this.exchangeId});

  @override
  List<Object?> get props => [exchangeId];
}

class SearchSymbolEvent extends PriceAlertsEvent {
  final String filter;

  const SearchSymbolEvent({required this.filter});

  @override
  List<Object?> get props => [filter];
}

class SelectSymbolEvent extends PriceAlertsEvent {
  final String symbolId;

  const SelectSymbolEvent({required this.symbolId});

  @override
  List<Object?> get props => [symbolId];
}


class CreatePriceAlertEvent extends PriceAlertsEvent {
  final CreatePriceAlertReq reqData;

  const CreatePriceAlertEvent({required this.reqData});

  @override
  List<Object?> get props => [];
}

class AddPriceAlertInListEvent extends PriceAlertsEvent {
  final AlertListResponse alertData;

  const AddPriceAlertInListEvent({required this.alertData});

  @override
  List<Object?> get props => [alertData];
}

class RemovePriceAlertFromListEvent extends PriceAlertsEvent {
  final AlertListResponse alertData;

  const RemovePriceAlertFromListEvent({required this.alertData});

  @override
  List<Object?> get props => [alertData];
}

class DeletePriceAlertEvent extends PriceAlertsEvent {
  final AlertListResponse alertData;

  const DeletePriceAlertEvent({required this.alertData});

  @override
  List<Object?> get props => [alertData];
}
