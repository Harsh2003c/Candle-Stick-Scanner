import 'package:css_flutter/Api/ApiCalls.dart';
import 'package:css_flutter/Api/ApiList.dart';
import 'package:css_flutter/Api/ResponseModels/ApiResponse.dart';
import 'package:css_flutter/Api/ResponseModels/Notification/NotificationResponseModels.dart';
import 'package:css_flutter/Repositories/Notification/NotificationRepo.dart';
import 'package:css_flutter/Utils/Either.dart';

class NotificationRepoImpl implements NotificationRepo {
  @override
  Future<Either<String, List<NotificationDataResponse>>> fetchNotificationList({required String userId}) {
    return handleListApiResponse<NotificationDataResponse>(
      apiCall: ApiCalls.callApiData(
        url: ApiList.getNotificationListUrl,
        requestModel: {
          'user_id': userId,
        }
      ),
      // isLogResponse: true,
      fromJson: (json) {
        return NotificationDataResponse.fromJson(json);
      },
    );
  }

  @override
  Future<Either<String, List<TriggeredNotificationResponse>>> fetchTriggeredNotificationList({required String userId}) {
    return handleListApiResponse<TriggeredNotificationResponse>(
      apiCall: ApiCalls.callApiData(
        url: ApiList.getTriggeredNotificationListUrl,
        requestModel: {
          'user_id': userId,
        }
      ),
      // isLogResponse: true,
      fromJson: (json) {
        return TriggeredNotificationResponse.fromJson(json);
      },
    );
  }

  @override
  Future<Either<String, CreateNotificationAlertResponse>> createNotificationAlert({required CreateNotificationAlertReq reqData}) {
    return handleApiResponse<CreateNotificationAlertResponse>(
      apiCall: ApiCalls.callApiData(
        url: ApiList.createNotificationAlert,
        requestModel: reqData
      ),
      // isLogResponse: true,
      fromJson: (json) {
        return CreateNotificationAlertResponse.fromJson(json);
      },
    );
  }

  @override
  Future<Either<String, ApiResponse>> toggleNotification({required String notificationId, required bool isEnable}) {
    return handleApiResponse<ApiResponse>(
      apiCall: ApiCalls.callApiData(
        url: ApiList.toggleNotificationUrl,
        requestModel: {
          'id': notificationId,
          'is_enable': isEnable,
        },
      ),
      // isLogResponse: true,
      fromJson: (json) {
        return ApiResponse.fromJson(json, (p0) => null);
      },
    );
  }

  @override
  Future<Either<String, ApiResponse>> deleteNotification({required String notificationId}) {
    return handleApiResponse<ApiResponse>(
      apiCall: ApiCalls.callApiData(
        url: ApiList.deleteNotificationUrl,
        requestModel: {
          'id': notificationId,
        },
      ),
      // isLogResponse: true,
      fromJson: (json) {
        return ApiResponse.fromJson(json, (p0) => null);
      },
    );
  }
}