import 'dart:convert';

import 'package:css_flutter/Api/ResponseModels/ApiResponse.dart';
import 'package:css_flutter/Utils/AppController.dart';

abstract class Either<L, R> {
  T fold<T>(T Function(L l) leftFn, T Function(R r) rightFn);

  bool isLeft();
  bool isRight();
}

class Left<L, R> extends Either<L, R> {
  final L _value;

  Left(this._value);

  @override
  T fold<T>(T Function(L l) leftFn, T Function(R r) rightFn) => leftFn(_value);

  @override
  bool isLeft() => true;

  @override
  bool isRight() => false;
}

class Right<L, R> extends Either<L, R> {
  final R _value;

  Right(this._value);

  @override
  T fold<T>(T Function(L l) leftFn, T Function(R r) rightFn) => rightFn(_value);

  @override
  bool isLeft() => false;

  @override
  bool isRight() => true;
}

Future<Either<String, T>> handleApiResponse<T>({
  required Future<dynamic> apiCall,
  required T Function(Map<String, dynamic>) fromJson,
  bool isLogResponse = false,
}) async {
  try {
    final response = await apiCall;

    if (isLogResponse) {
      printLog(tag: 'API_RESPONSE', msg: jsonEncode(response));
    }

    if (response == null) {
      return Left("Something went wrong: response was null");
    } else if (response is String) {
      if(response.contains("{") && response.contains("}")) {
        Map<String, dynamic> jsonResponse = jsonDecode(response);
        final parsedResponse = ApiResponse<T>.fromJson(jsonResponse, fromJson);
        if (parsedResponse.status) {
          if (parsedResponse.data != null) {
            return Right(parsedResponse.data as T);
          } else {
            if (parsedResponse.status) {
              return Right(parsedResponse as T);
            } else {
              return Left("No data found.");
            }
          }
        } else {
          return Left(parsedResponse.message);
        }
      }
      return Left(response);
    } else if (response is Map<String, dynamic>) {
      // ✅ Parse the generic ApiResponse
      final parsedResponse = ApiResponse<T>.fromJson(response, fromJson);
      if (parsedResponse.status) {
        if (parsedResponse.data != null) {
          return Right(parsedResponse.data as T);
        } else {
          if (parsedResponse.status) {
            return Right(parsedResponse as T);
          } else {
            return Left("No data found.");
          }
        }
      } else {
        return Left(parsedResponse.message);
      }
    } else {
      return Left("Unexpected response format");
    }
  } catch (e, st) {
    printLog(tag: 'API_ERROR', msg: '$e\n$st');
    return Left(e.toString());
  }
}

Future<Either<String, List<T>>> handleListApiResponse<T>({
  required Future<dynamic> apiCall,
  required T Function(Map<String, dynamic>) fromJson,
  bool isLogResponse = false,
}) async {
  try {
    final response = await apiCall;

    if (isLogResponse) {
      printLog(tag: 'API_LIST_RESPONSE', msg: jsonEncode(response));
    }

    if (response == null) {
      return Left("Something went wrong: response was null");
    } else if (response is String) {
      return Left(response);
    } else if (response is Map<String, dynamic>) {
      final parsedResponse = ApiListResponse<T>.fromJson(response, fromJson);

      if (parsedResponse.status) {
        if (parsedResponse.data != null && parsedResponse.data!.isNotEmpty) {
          return Right(parsedResponse.data!);
        } else {
          return Left("No data found.");
        }
      } else {
        return Left(parsedResponse.message);
      }
    } else {
      return Left("Unexpected response format");
    }
  } catch (e, st) {
    printLog(tag: 'API_LIST_ERROR', msg: '$e\n$st');
    return Left(e.toString());
  }
}


