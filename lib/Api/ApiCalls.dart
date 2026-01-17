import 'dart:convert';
import 'dart:io';

import 'package:css_flutter/Api/ResponseModels/AppData/AppDataApiResponses.dart';
import 'package:css_flutter/Utils/AppController.dart';
import 'package:css_flutter/Utils/Constant.dart';
import 'package:css_flutter/Utils/SharedPref.dart';
import 'package:css_flutter/Utils/SharedWidgets.dart';
import 'package:dio/dio.dart';

class ApiCalls {

  static CancelToken? _lastIssuedToken;
  static const ignoredResponse = "_IGNORED_";

  static Future<Dio> _getDio({bool authorized = true}) async {
    final dio = Dio();
    if (authorized) {
      dio.options.headers['Authorization'] = 'Bearer ${Constant.clientToken}';
    }
    dio.options = BaseOptions(
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 60),
      sendTimeout: const Duration(seconds: 30),
    );
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        if (Constant.clientToken.isEmpty) {
          Constant.clientToken = await SharedPref.readPreferenceValue(Constant.keyToken, PrefEnum.string);
        }

        if (authorized) options.headers['Authorization'] = 'Bearer ${Constant.clientToken}';
        return handler.next(options);
      },
      onError: (e, handler) async {
        if (Constant.currentUser != null && Constant.guestData != null && e.response?.statusCode != null &&
            (e.response?.statusCode == 401 || e.response?.statusCode == 403)) {
          //TODO: Call Refresh Token API
          RegenerateTokenReq regenerateTokenReq = RegenerateTokenReq(
            token: Constant.currentUser?.jwtToken,
            deviceOs: Constant.devicePlatform,
            ipAddress: Constant.deviceIpAddress,
            deviceId: Constant.deviceUniqueId,
          );
          RegenerateTokenResponse regenerateTokenResponse = await AppController.regenerateToken(regenerateTokenReq);
          Constant.clientToken = regenerateTokenResponse.jwtToken ?? '';
          e.requestOptions.headers['Authorization'] = 'Bearer ${Constant.clientToken}';

          return handler.resolve(await dio.fetch(e.requestOptions));
        }
        return handler.next(e);
      },
    ));

    return dio;
  }

  /*static Future<dynamic> callApiData({
    dynamic requestModel,
    required String url,
    bool? authorized,
    bool hideErrMsg = false,
  }) async {
    try {
      log("Request URL = $url", name: "TAG");
      log("Request Model = ${jsonEncode(requestModel)}", name: "TAG");

      Response response = await _getDio(authorized: authorized ?? true).post(
        url,
        data: jsonEncode(requestModel),
      );
      log("Response status or statusCode  = ${response.statusCode}",
          name: "TAG");
      if (response.statusCode == HttpStatus.ok) {
        if (response.data != null) {
          return response.data;
        } else {
          return response.statusCode;
        }
      } else {
        return null;
      }
    } on DioException catch (e) {
      log("Error = ${e.response}", name: url);
      if (!hideErrMsg) {
        SharedWidgets.showSnackBar(messageText: e.response.toString(), isError: true);
      }
      return e.response;
    }
  }*/

//TODO: Dynamic Function
  static Future<dynamic> callApiData({
    dynamic requestModel,
    required String url,
    bool? authorized,
    bool hideErrMsg = false,
    bool isCancellable = false,
  }) async {
    CancelToken? currentToken;

    if (isCancellable) {
      _lastIssuedToken?.cancel("Cancelled due to new request");
      currentToken = CancelToken();
      _lastIssuedToken = currentToken;
    }

    try {
      printLog(tag: "Request URL", msg: url);
      printLog(tag: "Request Model", msg: jsonEncode(requestModel));

      final Dio dio = await _getDio(authorized: authorized ?? true);

      final response = await dio.post(
        url,
        data: jsonEncode(requestModel),
        cancelToken: isCancellable ? currentToken : null,
      );

      if (isCancellable && currentToken != _lastIssuedToken) {
        printLog(msg: "Response ignored due to being an outdated request.");
        return ignoredResponse;
      }

      printLog(tag: "Response status", msg: "${response.statusCode}");
      return response.data ?? response.statusCode;
    } on DioException catch (e) {
      if (isCancellable && currentToken != _lastIssuedToken) {
        printLog(msg: "Cancelled/ignored older request.");
        return ignoredResponse;
      }

      if (CancelToken.isCancel(e)) {
        printLog(msg: "Request cancelled: ${e.message}");
        return ignoredResponse;
      }

      final errorBody = e.response?.toString() ?? "";

      printLog(tag: "API Error (${url.split("/").last})", msg: "${e.response}", fromCatch: true,);

      if (!hideErrMsg && errorBody.trim().isNotEmpty && errorBody != 'null') {
        if (errorBody.toLowerCase().contains('</')) {
          SharedWidgets.showSnackBar(
            messageText: "Updating... Please wait and try again",
            isError: true,
          );
          return "Updating... Please wait and try again";
        } else {
          SharedWidgets.showSnackBar(messageText: errorBody, isError: true,);
        }
      }

      return errorBody;
    }
  }

  static Future<dynamic> callGetReqWithData({
    dynamic requestModel,
    required String url,
    bool? authorized,
    bool hideErrMsg = false,
    bool isCancellable = false,
  }) async {
    CancelToken? currentToken;

    if (isCancellable) {
      _lastIssuedToken?.cancel("Cancelled due to new request");
      currentToken = CancelToken();
      _lastIssuedToken = currentToken;
    }

    try {
      printLog(tag: "Request URL", msg: url);
      printLog(tag: "Request Model", msg: jsonEncode(requestModel));

      final Dio dio = await _getDio(authorized: authorized ?? true);

      final response = await dio.request(
        url,
        data: jsonEncode(requestModel),
        cancelToken: isCancellable ? currentToken : null,
      );

      if (isCancellable && currentToken != _lastIssuedToken) {
        printLog(msg: "Response ignored due to being an outdated request.");
        return ignoredResponse;
      }

      printLog(tag: "Response status", msg: "${response.statusCode}");
      return response.data ?? response.statusCode;
    } on DioException catch (e) {
      if (isCancellable && currentToken != _lastIssuedToken) {
        printLog(msg: "Cancelled/ignored older request.");
        return ignoredResponse;
      }

      if (CancelToken.isCancel(e)) {
        printLog(msg: "Request cancelled: ${e.message}");
        return ignoredResponse;
      }

      final errorBody = e.response?.toString() ?? "";

      printLog(tag: "API Error (${url.split("/").last})", msg: "${e.response}", fromCatch: true,);

      if (!hideErrMsg && errorBody.trim().isNotEmpty && errorBody != 'null') {
        if (errorBody.toLowerCase().contains('</')) {
          SharedWidgets.showSnackBar(
            messageText: "Updating... Please wait and try again",
            isError: true,
          );
          return "Updating... Please wait and try again";
        } else {
          SharedWidgets.showSnackBar(messageText: errorBody, isError: true,);
        }
      }

      return errorBody;
    }
  }

  static Future<dynamic> callDeleteApiReq({
    dynamic requestModel,
    required String url,
    bool? authorized,
    bool hideErrMsg = false,
    bool isCancellable = false,
  }) async {
    CancelToken? currentToken;

    if (isCancellable) {
      _lastIssuedToken?.cancel("Cancelled due to new request");
      currentToken = CancelToken();
      _lastIssuedToken = currentToken;
    }

    try {
      printLog(tag: "Request URL", msg: url);
      printLog(tag: "Request Model", msg: jsonEncode(requestModel));

      final Dio dio = await _getDio(authorized: authorized ?? true);

      final response = await dio.delete(
        url,
        data: jsonEncode(requestModel),
        cancelToken: isCancellable ? currentToken : null,
      );

      if (isCancellable && currentToken != _lastIssuedToken) {
        printLog(msg: "Response ignored due to being an outdated request.");
        return ignoredResponse;
      }

      printLog(tag: "Response status", msg: "${response.statusCode}");
      return response.data ?? response.statusCode;
    } on DioException catch (e) {
      if (isCancellable && currentToken != _lastIssuedToken) {
        printLog(msg: "Cancelled/ignored older request.");
        return ignoredResponse;
      }

      if (CancelToken.isCancel(e)) {
        printLog(msg: "Request cancelled: ${e.message}");
        return ignoredResponse;
      }

      final errorBody = e.response?.toString() ?? "";

      printLog(tag: "API Error (${url.split("/").last})", msg: "${e.response}", fromCatch: true,);

      if (!hideErrMsg && errorBody.trim().isNotEmpty && errorBody != 'null') {
        if (errorBody.toLowerCase().contains('</')) {
          SharedWidgets.showSnackBar(
            messageText: "Updating... Please wait and try again",
            isError: true,
          );
          return "Updating... Please wait and try again";
        } else {
          SharedWidgets.showSnackBar(messageText: errorBody, isError: true,);
        }
      }

      return errorBody;
    }
  }

  static Future<bool?> callBoolApiData({
    dynamic requestModel,
    required String url,
    bool? authorized
  }) async {
    try {
      printLog(tag: "Request URL", msg: url,);
      printLog(tag: "Request Model", msg: jsonEncode(requestModel).toString(),);
      final Dio dio = await _getDio(authorized: authorized ?? true);
      Response response = await dio.post(
        url,
        data: jsonEncode(requestModel),
      );
      printLog(tag: "Response status or statusCode", msg: "${response.statusCode}",);
      if (response.statusCode == HttpStatus.ok) {
        return true;
      } else {
        return false;
      }
    } on DioException catch (e) {
      printLog(tag: "Error Bool api", msg: "${e.response}", fromCatch: true);
    }
    return null;
  }

  static Future<dynamic> getAsync({
    required String url,
    bool? authorized,
    bool hideErrMsg = false,
  }) async {
    try {
      printLog(tag: "Request URL", msg: url,);
      final Dio dio = await _getDio(authorized: authorized ?? true);
      Response response = await dio.get(url);

      if (response.statusCode == HttpStatus.ok) {
        if (response.data != null) {
          return response.data;
        } else {
          return response.statusCode;
        }
      } else {
        return null;
      }
    } on DioException catch (e) {
      printLog(tag: "ErrorInGetApi", msg: "${e.response}", fromCatch: true);

      if (!hideErrMsg && e.response != null && e.response.toString().trim().isNotEmpty && e.response.toString() != 'null') {
        if(e.response.toString().toLowerCase().contains('</')){
          SharedWidgets.showSnackBar(messageText: "Updating... Please wait and try again", isError: true);
        }else{
          SharedWidgets.showSnackBar(messageText: e.response.toString(), isError: true);
        }
      }
      return e.response.toString();
    }
  }
}
