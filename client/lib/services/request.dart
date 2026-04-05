// ignore_for_file: avoid_print

import 'package:dio/dio.dart';
import '../core/api_config.dart';
import '../core/logger.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final String? endpoint;

  ApiException(this.message, {this.statusCode, this.endpoint});

  @override
  String toString() =>
      'ApiException: $message (Status: $statusCode, Endpoint: $endpoint)';
}

class NetworkException extends ApiException {
  NetworkException(String message, {String? endpoint})
      : super(message, endpoint: endpoint);
}

class TimeoutException extends ApiException {
  TimeoutException(String message, {String? endpoint})
      : super(message, endpoint: endpoint);
}

class ServerException extends ApiException {
  ServerException(String message, {int? statusCode, String? endpoint})
      : super(message, statusCode: statusCode, endpoint: endpoint);
}

class NotFoundException extends ApiException {
  NotFoundException(String message, {String? endpoint})
      : super(message, statusCode: 404, endpoint: endpoint);
}

final dio = Dio(
  BaseOptions(
    headers: {
      "bypass-tunnel-reminder": "true",
    },
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 15),
    sendTimeout: const Duration(seconds: 10),
  ),
);

// For backward compatibility in UI components (images, etc)
String get baseUrl =>
    ApiConfig.baseUrl + (ApiConfig.baseUrl.endsWith('/') ? '' : '/');

String _getErrorMessage(DioException error) {
  switch (error.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
      return 'Connection timed out. Please check your internet connection.';
    case DioExceptionType.badCertificate:
      return 'Security certificate error. Please try again later.';
    case DioExceptionType.badResponse:
      final statusCode = error.response?.statusCode;
      if (statusCode == 404) {
        return 'Resource not found.';
      } else if (statusCode == 401) {
        return 'Unauthorized. Please log in again.';
      } else if (statusCode == 403) {
        return 'Access denied.';
      } else if (statusCode == 500) {
        return 'Server error. Please try again later.';
      } else if (statusCode != null && statusCode >= 400 && statusCode < 500) {
        return 'Request failed. Please check your input.';
      } else {
        return 'Server error occurred. Please try again.';
      }
    case DioExceptionType.cancel:
      return 'Request was cancelled.';
    case DioExceptionType.connectionError:
      return 'No internet connection. Please check your network.';
    case DioExceptionType.unknown:
      if (error.error.toString().contains('SocketException')) {
        return 'No internet connection. Please check your network.';
      }
      return 'An unexpected error occurred. Please try again.';
  }
}

Future<Response> _retryRequest(Future<Response> Function() requestFunc,
    {int maxRetries = 3}) async {
  int attempts = 0;
  while (attempts < maxRetries) {
    try {
      return await requestFunc();
    } on DioException catch (e) {
      attempts++;
      if (attempts >= maxRetries ||
          e.type == DioExceptionType.badResponse ||
          (e.response?.statusCode != null &&
              e.response!.statusCode! >= 400 &&
              e.response!.statusCode! < 500)) {
        rethrow;
      }
      await Future.delayed(Duration(milliseconds: 500 * attempts));
    }
  }
  throw Exception('Max retries exceeded');
}

Future<Response> get(String url, [dynamic data]) async {
  final fullUrl = "${ApiConfig.clientBaseUrl}/$url";
  AppLogger.httpRequest('GET', fullUrl, body: data);

  try {
    final Response response = await _retryRequest(() => dio.get(
          fullUrl,
          queryParameters: data != null ? data : null,
        ));
    AppLogger.httpResponse('GET', fullUrl, response.statusCode,
        body: response.data);
    return response;
  } on DioException catch (e) {
    final message = _getErrorMessage(e);
    AppLogger.httpError('GET', fullUrl, error: e);

    final statusCode = e.response?.statusCode;
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      throw TimeoutException(message, endpoint: url);
    } else if (statusCode == 404) {
      throw NotFoundException(message, endpoint: url);
    } else if (statusCode != null && statusCode >= 500) {
      throw ServerException(message, statusCode: statusCode, endpoint: url);
    } else if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.unknown) {
      throw NetworkException(message, endpoint: url);
    } else {
      throw ApiException(message, statusCode: statusCode, endpoint: url);
    }
  } catch (e) {
    AppLogger.httpError('GET', fullUrl, error: e);
    throw ApiException('An unexpected error occurred', endpoint: url);
  }
}

Future<Response> post(String url, dynamic data) async {
  final fullUrl = "${ApiConfig.clientBaseUrl}/$url";
  AppLogger.httpRequest('POST', fullUrl, body: data);

  try {
    final Response response =
        await _retryRequest(() => dio.post(fullUrl, data: data));
    AppLogger.httpResponse('POST', fullUrl, response.statusCode,
        body: response.data);
    return response;
  } on DioException catch (e) {
    final message = _getErrorMessage(e);
    AppLogger.httpError('POST', fullUrl, error: e);

    final statusCode = e.response?.statusCode;
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      throw TimeoutException(message, endpoint: url);
    } else if (statusCode == 404) {
      throw NotFoundException(message, endpoint: url);
    } else if (statusCode != null && statusCode >= 500) {
      throw ServerException(message, statusCode: statusCode, endpoint: url);
    } else if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.unknown) {
      throw NetworkException(message, endpoint: url);
    } else {
      throw ApiException(message, statusCode: statusCode, endpoint: url);
    }
  } catch (e) {
    AppLogger.httpError('POST', fullUrl, error: e);
    throw ApiException('An unexpected error occurred', endpoint: url);
  }
}

Future<Response> put(String url, dynamic data) async {
  final fullUrl = "${ApiConfig.clientBaseUrl}/$url";
  AppLogger.httpRequest('PUT', fullUrl, body: data);

  try {
    final Response response =
        await _retryRequest(() => dio.put(fullUrl, data: data));
    AppLogger.httpResponse('PUT', fullUrl, response.statusCode,
        body: response.data);
    return response;
  } on DioException catch (e) {
    final message = _getErrorMessage(e);
    AppLogger.httpError('PUT', fullUrl, error: e);

    final statusCode = e.response?.statusCode;
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      throw TimeoutException(message, endpoint: url);
    } else if (statusCode == 404) {
      throw NotFoundException(message, endpoint: url);
    } else if (statusCode != null && statusCode >= 500) {
      throw ServerException(message, statusCode: statusCode, endpoint: url);
    } else if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.unknown) {
      throw NetworkException(message, endpoint: url);
    } else {
      throw ApiException(message, statusCode: statusCode, endpoint: url);
    }
  } catch (e) {
    AppLogger.httpError('PUT', fullUrl, error: e);
    throw ApiException('An unexpected error occurred', endpoint: url);
  }
}

Future<Response> delete(String url, [dynamic data]) async {
  final fullUrl = "${ApiConfig.clientBaseUrl}/$url";
  AppLogger.httpRequest('DELETE', fullUrl, body: data);

  try {
    final Response response = await _retryRequest(() => dio.delete(
          fullUrl,
          data: data,
        ));
    AppLogger.httpResponse('DELETE', fullUrl, response.statusCode,
        body: response.data);
    return response;
  } on DioException catch (e) {
    final message = _getErrorMessage(e);
    AppLogger.httpError('DELETE', fullUrl, error: e);

    final statusCode = e.response?.statusCode;
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      throw TimeoutException(message, endpoint: url);
    } else if (statusCode == 404) {
      throw NotFoundException(message, endpoint: url);
    } else if (statusCode != null && statusCode >= 500) {
      throw ServerException(message, statusCode: statusCode, endpoint: url);
    } else if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.unknown) {
      throw NetworkException(message, endpoint: url);
    } else {
      throw ApiException(message, statusCode: statusCode, endpoint: url);
    }
  } catch (e) {
    AppLogger.httpError('DELETE', fullUrl, error: e);
    throw ApiException('An unexpected error occurred', endpoint: url);
  }
}
