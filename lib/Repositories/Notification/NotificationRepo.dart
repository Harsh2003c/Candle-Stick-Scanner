import 'package:css_flutter/Api/ResponseModels/ApiResponse.dart';
import 'package:css_flutter/Api/ResponseModels/Notification/NotificationResponseModels.dart';
import 'package:css_flutter/Utils/Either.dart';

abstract class NotificationRepo {
  Future<Either<String, List<NotificationDataResponse>>> fetchNotificationList({required String userId});
  Future<Either<String, List<TriggeredNotificationResponse>>> fetchTriggeredNotificationList({required String userId});
  Future<Either<String, CreateNotificationAlertResponse>> createNotificationAlert({required CreateNotificationAlertReq reqData});
  Future<Either<String, ApiResponse>> toggleNotification({required String notificationId, required bool isEnable});
  Future<Either<String, ApiResponse>> deleteNotification({required String notificationId});
}