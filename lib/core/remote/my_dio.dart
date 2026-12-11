import 'dart:developer';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart' as dio;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';

import '../errors/exceptions.dart';
import '../local/app_cached.dart';
import '../local/app_config.dart';
import '../local/cache_helper.dart';
import '../utils/global_keys.dart';

enum DioType { get, post, delete, put, patch }

String _currentLocale(String? lang) {
  if (lang != null && lang.isNotEmpty) return lang;
  return navigatorKey.currentState!.context.locale.languageCode;
}

Future<Map<String, dynamic>> myDio({
  required String endPoint,
  required DioType dioType,
  dynamic dioBody,
  String? token,
  String? lang,
}) async {
  final connectivityResult = await Connectivity().checkConnectivity();
  final locale = _currentLocale(lang);

  final options = dio.BaseOptions(
    connectTimeout: const Duration(seconds: 11),
    baseUrl: AppConfig.baseUrl,
    headers: {
      'Accept': 'application/json',
      'Accept-Language': locale,
      if (token != null)
        'Authorization': 'Bearer $token'
      else if (CacheHelper.getData(key: AppCached.token) != null)
        'Authorization': 'Bearer ${CacheHelper.getData(key: AppCached.token)}',
    },
  );

  final dioClient = dio.Dio(options);

  try {
    if (_hasNoConnection(connectivityResult)) {
      if (kDebugMode) {
        log('No internet connection');
      }
      throw NoInternetConnectionException();
    }

    late final dio.Response response;

    switch (dioType) {
      case DioType.get:
        response = await dioClient.get(endPoint, queryParameters: dioBody);
      case DioType.post:
        response = await dioClient.post(endPoint, data: dioBody);
      case DioType.delete:
        response = await dioClient.delete(endPoint, data: dioBody);
      case DioType.put:
        response = await dioClient.put(endPoint, data: dioBody);
      case DioType.patch:
        response = await dioClient.patch(endPoint, data: dioBody);
    }

    if (kDebugMode) {
      log('Response Status Code >>> ${response.statusCode}');
    }

    return _mapSuccessResponse(response.data);
  } on dio.DioException catch (e) {
    _handleDioError(e);
  }
}

bool _hasNoConnection(List<ConnectivityResult> results) {
  return results.contains(ConnectivityResult.none);
}

Map<String, dynamic> _mapSuccessResponse(dynamic data) {
  if (data is! Map) {
    throw const ServerException('Invalid response');
  }

  final payload = Map<String, dynamic>.from(data);
  if (payload['status'] != true) {
    throw ServerException(_extractErrorMessage(payload, ''));
  }

  return responseMap(
    status: true,
    message: payload['message']?.toString() ?? '',
    data: payload['data'],
  );
}

Never _handleDioError(dio.DioException error) {
  if (kDebugMode) {
    log('ERROR STATUS >>> ${error.response?.statusCode}');
    log('ERROR DATA >>> ${error.response?.data}');
    log('ERROR >>> ${error.message}');
  }

  switch (error.type) {
    case dio.DioExceptionType.connectionTimeout:
    case dio.DioExceptionType.receiveTimeout:
    case dio.DioExceptionType.sendTimeout:
    case dio.DioExceptionType.transformTimeout:
    case dio.DioExceptionType.connectionError:
      throw NoInternetConnectionException();

    case dio.DioExceptionType.badCertificate:
      throw ServerException(error.message ?? 'Invalid certificate');

    case dio.DioExceptionType.badResponse:
      final statusCode = error.response?.statusCode ?? 0;
      final data = error.response?.data;

      switch (statusCode) {
        case 400:
          throw BadRequestException(_extractErrorMessage(data, 'Bad Request'));
        case 401:
          CacheHelper.deleteData(key: AppCached.token);
          throw UnauthorizedException(
            _extractErrorMessage(data, 'Unauthorized'),
          );
        case 403:
          throw UnauthorizedException(
            _extractErrorMessage(data, 'Unauthorized'),
          );
        case 404:
          throw NotFoundException(_extractErrorMessage(data, 'Not Found'));
        case 409:
          throw ConflictException(_extractErrorMessage(data, 'Conflict'));
        case 500:
          throw InternalServerErrorException(
            _extractErrorMessage(data, 'Internal Server Error'),
          );
        default:
          throw InternalServerErrorException(
            _extractErrorMessage(data, 'Internal Server Error'),
          );
      }

    case dio.DioExceptionType.cancel:
      throw const ServerException('Request Cancelled');

    case dio.DioExceptionType.unknown:
      throw ServerException(
        _extractErrorMessage(
          error.response?.data,
          error.message ?? 'Unexpected Error',
        ),
      );
  }
}

String _extractErrorMessage(dynamic data, String fallback) {
  if (data is Map) {
    final message = data['message'];
    if (message != null) {
      final text = message.toString().trim();
      if (text.isNotEmpty) return text;
    }
  } else if (data is String) {
    final text = data.trim();
    if (text.isNotEmpty) return text;
  }
  return fallback;
}

Map<String, dynamic> responseMap({
  bool? status,
  String? message,
  dynamic data,
}) {
  return {'status': status ?? false, 'message': message ?? '', 'data': data};
}
