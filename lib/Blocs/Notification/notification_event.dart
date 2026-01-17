part of 'notification_bloc.dart';

sealed class NotificationEvent extends Equatable {
  const NotificationEvent();
}

class FetchCreatedNotificationListEvent extends NotificationEvent {
  final String userId;

  const FetchCreatedNotificationListEvent({required this.userId});

  @override
  List<Object?> get props => [userId];
}

class FetchTriggeredNotificationListEvent extends NotificationEvent {
  final String userId;

  const FetchTriggeredNotificationListEvent({required this.userId});

  @override
  List<Object?> get props => [userId];
}

class ToggleNotificationEvent extends NotificationEvent {
  final int index;
  final String notificationId;
  final bool isEnable;

  const ToggleNotificationEvent({
    required this.index,
    required this.notificationId,
    required this.isEnable,
  });

  @override
  List<Object?> get props => throw UnimplementedError();
}

class DeleteNotificationEvent extends NotificationEvent {
  final int index;
  final String notificationId;

  const DeleteNotificationEvent({
    required this.index,
    required this.notificationId,
  });

  @override
  List<Object?> get props => throw UnimplementedError();
}

class CreateNotificationAlertEvent extends NotificationEvent {
  final CreateNotificationAlertReq reqData;

  const CreateNotificationAlertEvent({required this.reqData});

  @override
  List<Object?> get props => [reqData];
}

class AddNotificationInListEvent extends NotificationEvent {
  final NotificationDataResponse notificationData;

  const AddNotificationInListEvent({required this.notificationData});

  @override
  List<Object?> get props => [notificationData];
}

class UpdateNotificationStatusEvent extends NotificationEvent {
  final int index;
  final int tabIndex;
  final bool isEnabled;

  const UpdateNotificationStatusEvent({
    required this.index,
    required this.tabIndex,
    required this.isEnabled,
  });

  @override
  List<Object?> get props => [index, isEnabled, tabIndex];
}

class DeleteNotificationInListEvent extends NotificationEvent {
  final int index;
  final int tabIndex;

  const DeleteNotificationInListEvent({
    required this.index,
    required this.tabIndex,
  });

  @override
  List<Object?> get props => [index, tabIndex];
}
