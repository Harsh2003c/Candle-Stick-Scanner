part of 'notification_bloc.dart';

sealed class NotificationState extends Equatable {
  const NotificationState();
}

final class NotificationInitial extends NotificationState {
  @override
  List<Object> get props => [];
}

class CreatedNotificationScreenActionState extends NotificationState {
  @override
  List<Object?> get props => [];
}


class FetchNotificationsLoadingState extends NotificationState {
  @override
  List<Object?> get props => [];
}

class FetchNotificationsCompleteState extends NotificationState {
  final List<NotificationDataResponse> candleStickNotificationList;
  final List<NotificationDataResponse> wkBreakOutNotificationList;
  final List<NotificationDataResponse> dayBreakOutNotificationList;

  const FetchNotificationsCompleteState({
    required this.candleStickNotificationList,
    required this.wkBreakOutNotificationList,
    required this.dayBreakOutNotificationList,
  });

  FetchNotificationsCompleteState copyWith({
    List<NotificationDataResponse>? candleStickNotificationList,
    List<NotificationDataResponse>? wkBreakOutNotificationList,
    List<NotificationDataResponse>? dayBreakOutNotificationList,
  }) {
    return FetchNotificationsCompleteState(
      candleStickNotificationList: candleStickNotificationList ?? this.candleStickNotificationList,
      wkBreakOutNotificationList: wkBreakOutNotificationList ?? this.wkBreakOutNotificationList,
      dayBreakOutNotificationList: dayBreakOutNotificationList ?? this.dayBreakOutNotificationList,
    );
  }

  @override
  List<Object?> get props => [
    candleStickNotificationList,
    wkBreakOutNotificationList,
    dayBreakOutNotificationList,
  ];
}

class FetchNotificationsErrorState extends NotificationState {
  final String error;

  const FetchNotificationsErrorState({required this.error});

  @override
  List<Object> get props => [error];
}

class FetchTriggeredNotificationsLoadingState extends NotificationState {
  @override
  List<Object?> get props => [];
}

class FetchTriggeredNotificationsCompleteState extends NotificationState {
  final Map<String, List<Notifications>> notificationTypesMap;

  const FetchTriggeredNotificationsCompleteState({
    required this.notificationTypesMap,
  });

  FetchTriggeredNotificationsCompleteState copyWith({
    Map<String, List<Notifications>>? notificationTypesMap,
  }) {
    return FetchTriggeredNotificationsCompleteState(
      notificationTypesMap: notificationTypesMap ?? this.notificationTypesMap,
    );
  }

  @override
  List<Object?> get props => [
    notificationTypesMap,
  ];
}

class FetchTriggeredNotificationsErrorState extends NotificationState {
  final String error;

  const FetchTriggeredNotificationsErrorState({required this.error});

  @override
  List<Object> get props => [error];
}


class ToggleNotificationLoadingState extends CreatedNotificationScreenActionState {
  final int index;

  ToggleNotificationLoadingState({required this.index});
}

class ToggleNotificationCompleteState extends CreatedNotificationScreenActionState {
  final ApiResponse response;
  final int index;
  final bool isEnabled;

  ToggleNotificationCompleteState({
    required this.response,
    required this.index,
    required this.isEnabled,
  });
}

class ToggleNotificationErrorState extends NotificationState {
  final String error;

  const ToggleNotificationErrorState({required this.error});

  @override
  List<Object> get props => [error];
}


class DeleteNotificationLoadingState extends CreatedNotificationScreenActionState {
  final int index;

  DeleteNotificationLoadingState({required this.index});
}

class DeleteNotificationCompleteState extends CreatedNotificationScreenActionState {
  final ApiResponse response;
  final int index;

  DeleteNotificationCompleteState({
    required this.response,
    required this.index,
  });
}

class DeleteNotificationErrorState extends CreatedNotificationScreenActionState {
  final String error;

  DeleteNotificationErrorState({required this.error});

  @override
  List<Object> get props => [error];
}


class CreateNotificationAlertLoadingState extends NotificationState {
  @override
  List<Object?> get props => [];
}

class CreateNotificationAlertCompleteState extends NotificationState {
  final CreateNotificationAlertResponse notificationAlertResponse;

  const CreateNotificationAlertCompleteState({required this.notificationAlertResponse});

  @override
  List<Object?> get props => [notificationAlertResponse];
}

class CreateNotificationAlertErrorState extends NotificationState {
  final String error;

  const CreateNotificationAlertErrorState({required this.error});

  @override
  List<Object> get props => [error];
}