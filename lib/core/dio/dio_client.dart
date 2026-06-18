import 'package:dio/dio.dart';
import 'package:api_mundial/core/config/api_config.dart';

class DioClient {
  DioClient._();
  static Dio? _wc, _fd;
  static Dio get wc { _wc ??= Dio(BaseOptions(baseUrl: ApiConfig.wc26, connectTimeout: ApiConfig.timeout, receiveTimeout: ApiConfig.timeout)); return _wc!; }
  static Dio get fd { _fd ??= Dio(BaseOptions(baseUrl: ApiConfig.fd, connectTimeout: ApiConfig.timeout, receiveTimeout: ApiConfig.timeout, headers: {'X-Auth-Token': ApiConfig.fdKey})); return _fd!; }
}
