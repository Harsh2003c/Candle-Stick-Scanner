import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:css_flutter/Api/ResponseModels/ApiResponse.dart';
import 'package:css_flutter/Api/ResponseModels/Notification/NotificationResponseModels.dart';
import 'package:css_flutter/Repositories/Notification/NotificationRepo.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';
import 'package:equatable/equatable.dart';

part 'notification_event.dart';
part 'notification_state.dart';

class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {

  final _notificationRepo = getIt.get<NotificationRepo>();
  FetchNotificationsCompleteState? _cachedFetchState;

  NotificationBloc() : super(NotificationInitial()) {
    on<FetchCreatedNotificationListEvent>(fetchNotificationListEvent);
    on<FetchTriggeredNotificationListEvent>(fetchTriggeredNotificationListEvent);
    on<CreateNotificationAlertEvent>(createNotificationAlertEvent);
    on<AddNotificationInListEvent>(addNotificationInListEvent);
    on<ToggleNotificationEvent>(toggleNotificationEvent);
    on<UpdateNotificationStatusEvent>(updateNotificationStatusEvent);
    on<DeleteNotificationEvent>(deleteNotificationEvent);
    on<DeleteNotificationInListEvent>(deleteNotificationInListEvent);
  }

  FutureOr<void> fetchNotificationListEvent(FetchCreatedNotificationListEvent event, Emitter<NotificationState> emit) async {
    try {
      emit(FetchNotificationsLoadingState());
      Either<String, List<NotificationDataResponse>> response = await _notificationRepo.fetchNotificationList(userId: event.userId);
      response.fold(
        (error) {
          emit(FetchNotificationsErrorState(error: error));
          return;
        },
        (notificationsList) {

          Constant.totalCreatedNotificationsCount = notificationsList.length;

          List<NotificationDataResponse> candleStickNotificationList = notificationsList.where((element) {
            return (element.scannerName ?? '').toLowerCase().contains('candlestick patterns');
          }).toList();

          List<NotificationDataResponse> wkBreakOutNotificationList = notificationsList.where((element) {
            return (element.scannerName ?? '').toLowerCase().contains('52-wk breakout');
          }).toList();

          List<NotificationDataResponse> dayBreakOutNotificationList = notificationsList.where((element) {
            return (element.scannerName ?? '').toLowerCase().contains('day breakout');
          }).toList();

          _cachedFetchState = FetchNotificationsCompleteState(
            candleStickNotificationList: candleStickNotificationList,
            wkBreakOutNotificationList: wkBreakOutNotificationList,
            dayBreakOutNotificationList: dayBreakOutNotificationList,
          );
          emit(_cachedFetchState as FetchNotificationsCompleteState);
        },
      );
    } catch (e) {
      emit(FetchNotificationsErrorState(error: e.toString()));
    }
  }

  FutureOr<void> fetchTriggeredNotificationListEvent(FetchTriggeredNotificationListEvent event, Emitter<NotificationState> emit) async {
    emit(FetchTriggeredNotificationsLoadingState());
    try {
      Either<String, List<TriggeredNotificationResponse>> response = await _notificationRepo.fetchTriggeredNotificationList(userId: event.userId);
      response.fold(
        (error) {
          emit(FetchTriggeredNotificationsErrorState(error: error));
          return;
        },
        (notificationTypeList) {
          Map<String, List<Notifications>> map = {};
          for (TriggeredNotificationResponse notificationType in notificationTypeList) {
            final scannerName = (notificationType.scannerName ?? '').trim();

            if (Constant.scanners.any((element) => (element.scannerName ?? '').toLowerCase() == scannerName.toLowerCase())) {

              final existingList = map[scannerName] ?? [];
              final newNotifications = notificationType.notifications ?? [];

              map[scannerName] = [...existingList, ...newNotifications];
            }
          }
          emit(FetchTriggeredNotificationsCompleteState(
            notificationTypesMap: map,
          ));
        },
      );
    } catch (e) {
      emit(FetchTriggeredNotificationsErrorState(error: e.toString()));
    }
  }

  FutureOr<void> createNotificationAlertEvent(CreateNotificationAlertEvent event, Emitter<NotificationState> emit) async {
    try {
      emit(CreateNotificationAlertLoadingState());
      Either<String, CreateNotificationAlertResponse> response = await _notificationRepo.createNotificationAlert(reqData: event.reqData);
      response.fold(
        (error) {
          SharedWidgets.showSnackBar(messageText: error, isError: true);
          emit(CreateNotificationAlertErrorState(error: error));
          return;
        },
        (notificationsAlertData) {
          Constant.totalCreatedNotificationsCount++;
          emit(CreateNotificationAlertCompleteState(notificationAlertResponse: notificationsAlertData));
        },
      );
    } catch (e) {
      emit(CreateNotificationAlertErrorState(error: e.toString()));
    }
  }

  FutureOr<void> toggleNotificationEvent(ToggleNotificationEvent event, Emitter<NotificationState> emit) async {
    try {
      emit(ToggleNotificationLoadingState(index: event.index));
      Either<String, ApiResponse> response = await _notificationRepo.toggleNotification(
        notificationId: event.notificationId,
        isEnable: event.isEnable,
      );
      response.fold(
        (error) {
          SharedWidgets.showSnackBar(messageText: error, isError: true);
          emit(ToggleNotificationErrorState(error: error));
          return;
        },
        (toggleNotificationData) {
          emit(ToggleNotificationCompleteState(
            response: toggleNotificationData,
            index: event.index,
            isEnabled: event.isEnable,
          ));
        },
      );
    } catch (e) {
      emit(ToggleNotificationErrorState(error: e.toString()));
    }
  }

  FutureOr<void> deleteNotificationEvent(DeleteNotificationEvent event, Emitter<NotificationState> emit) async {
    try {
      emit(DeleteNotificationLoadingState(index: event.index));
      Either<String, ApiResponse> response = await _notificationRepo.deleteNotification(notificationId: event.notificationId);
      response.fold(
        (error) {
          SharedWidgets.showSnackBar(messageText: error, isError: true);
          emit(DeleteNotificationErrorState(error: error));
          return;
        },
        (toggleNotificationData) {
          Constant.totalCreatedNotificationsCount--;
          emit(DeleteNotificationCompleteState(
            response: toggleNotificationData,
            index: event.index,
          ));
        },
      );
    } catch (e) {
      emit(DeleteNotificationErrorState(error: e.toString()));
    }
  }

  FutureOr<void> addNotificationInListEvent(AddNotificationInListEvent event, Emitter<NotificationState> emit) async {
    _cachedFetchState ??= FetchNotificationsCompleteState(
        candleStickNotificationList: [],
        wkBreakOutNotificationList: [],
        dayBreakOutNotificationList: []
      );
    final currentState = _cachedFetchState;

    if ((event.notificationData.scannerName ?? '').toLowerCase().contains('candlestick pattern')) {
      final updatedList = List<NotificationDataResponse>.from(currentState!.candleStickNotificationList);
      updatedList.insert(0, event.notificationData);
      _cachedFetchState = currentState.copyWith(candleStickNotificationList: updatedList);
      emit(_cachedFetchState as FetchNotificationsCompleteState);
    }
    else if ((event.notificationData.scannerName ?? '').toLowerCase().contains('52-wk breakout')) {
      final updatedList = List<NotificationDataResponse>.from(currentState!.wkBreakOutNotificationList);
      updatedList.insert(0, event.notificationData);
      _cachedFetchState = currentState.copyWith(wkBreakOutNotificationList: updatedList);
      emit(_cachedFetchState as FetchNotificationsCompleteState);
    }
    else if ((event.notificationData.scannerName ?? '').toLowerCase().contains('day breakout')) {
      final updatedList = List<NotificationDataResponse>.from(currentState!.dayBreakOutNotificationList);
      updatedList.insert(0, event.notificationData);
      _cachedFetchState = currentState.copyWith(dayBreakOutNotificationList: updatedList);
      emit(_cachedFetchState as FetchNotificationsCompleteState);
    }
  }

  FutureOr<void> updateNotificationStatusEvent(UpdateNotificationStatusEvent event, Emitter<NotificationState> emit) async {
    if (_cachedFetchState == null) return;

    final currentState = _cachedFetchState;

    if (event.tabIndex == 0) {
      final updatedList = List<NotificationDataResponse>.from(currentState!.candleStickNotificationList);
      final notificationData = updatedList[event.index].copyWith(isEnable: event.isEnabled);
      updatedList[event.index] = notificationData;
      _cachedFetchState = currentState.copyWith(candleStickNotificationList: updatedList);
      emit(_cachedFetchState as FetchNotificationsCompleteState);
    }
    else if (event.tabIndex == 1) {
      final updatedList = List<NotificationDataResponse>.from(currentState!.wkBreakOutNotificationList);
      final notificationData = updatedList[event.index].copyWith(isEnable: event.isEnabled);
      updatedList[event.index] = notificationData;
      _cachedFetchState = currentState.copyWith(wkBreakOutNotificationList: updatedList);
      emit(_cachedFetchState as FetchNotificationsCompleteState);
    }
    else if (event.tabIndex == 2) {
      final updatedList = List<NotificationDataResponse>.from(currentState!.dayBreakOutNotificationList);
      final notificationData = updatedList[event.index].copyWith(isEnable: event.isEnabled);
      updatedList[event.index] = notificationData;
      _cachedFetchState = currentState.copyWith(dayBreakOutNotificationList: updatedList);
      emit(_cachedFetchState as FetchNotificationsCompleteState);
    }
  }

  FutureOr<void> deleteNotificationInListEvent(DeleteNotificationInListEvent event, Emitter<NotificationState> emit) async {
    if (_cachedFetchState == null) return;
    final currentState = _cachedFetchState;

    if (event.tabIndex == 0) {
      final updatedList = List<NotificationDataResponse>.from(currentState!.candleStickNotificationList);
      updatedList.removeAt(event.index);
      _cachedFetchState = currentState.copyWith(candleStickNotificationList: updatedList);
      emit(_cachedFetchState as FetchNotificationsCompleteState);
    }
    else if (event.tabIndex == 1) {
      final updatedList = List<NotificationDataResponse>.from(currentState!.wkBreakOutNotificationList);
      updatedList.removeAt(event.index);
      _cachedFetchState = currentState.copyWith(wkBreakOutNotificationList: updatedList);
      emit(_cachedFetchState as FetchNotificationsCompleteState);
    }
    else if (event.tabIndex == 2) {
      final updatedList = List<NotificationDataResponse>.from(currentState!.dayBreakOutNotificationList);
      updatedList.removeAt(event.index);
      _cachedFetchState = currentState.copyWith(dayBreakOutNotificationList: updatedList);
      emit(_cachedFetchState as FetchNotificationsCompleteState);
    }
  }

}
