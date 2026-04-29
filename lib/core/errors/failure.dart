import 'package:dio/dio.dart';

abstract class Failure {
  final String errmessage;

  const Failure(this.errmessage);
}

class ServerFailure extends Failure {
  const ServerFailure(super.message);

  factory ServerFailure.fromDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return const ServerFailure('Connection timed out. Please try again.');
      case DioExceptionType.sendTimeout:
        return const ServerFailure('Request took too long. Try again.');
      case DioExceptionType.receiveTimeout:
        return const ServerFailure('Server is taking too long to respond.');
      case DioExceptionType.badCertificate:
        return const ServerFailure('Security error. Please try again.');
      case DioExceptionType.cancel:
        return const ServerFailure('Request was cancelled.');
      case DioExceptionType.connectionError:
        return const ServerFailure('No internet connection.');
      case DioExceptionType.badResponse:
        return ServerFailure.fromResponse(
          e.response?.statusCode,
          e.response?.data,
        );
      case DioExceptionType.unknown:
        return ServerFailure(_handleUnknownError(e));
    }
  }

  factory ServerFailure.fromResponse(int? statusCode, dynamic data) {
    if (statusCode == null) {
      return const ServerFailure('Unexpected error occurred.');
    }

    if (statusCode >= 400 && statusCode < 500) {
      return ServerFailure(_extractMessage(data) ?? 'Request error.');
    } else if (statusCode >= 500) {
      return const ServerFailure('Server error. Please try later.');
    } else {
      return const ServerFailure('Something went wrong.');
    }
  }

  static String? _extractMessage(dynamic data) {
    try {
      if (data is Map<String, dynamic>) {
        return data['message'] ??
            data['error']?['message'] ??
            data['error_description'];
      }
    } catch (_) {}
    return null;
  }

  static String _handleUnknownError(DioException e) {
    if (e.message != null && e.message!.contains('SocketException')) {
      return 'No internet connection.';
    }
    return 'Unexpected error. Please try again.';
  }
}
