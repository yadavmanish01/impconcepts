import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../app_exceptions.dart';
import 'base_api_services.dart';

class NetworkApiServices extends BaseApiServices {
  static const int apiTimeoutSeconds = 4;

  Map<String, String> _buildHeaders({String? token, Map<String, String>? customHeaders}) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    if (customHeaders != null) {
      headers.addAll(customHeaders);
    }
    return headers;
  }

  @override
  Future<dynamic> getGetApiResponse(
    String url, {
    Map<String, String>? queryParams,
    String? token,
    Map<String, String>? headers,
  }) async {
    dynamic jsonResponse;
    final reqHeaders = _buildHeaders(token: token, customHeaders: headers);

    try {
      final uri = Uri.parse(url).replace(queryParameters: queryParams);
      final response = await http
          .get(uri, headers: reqHeaders)
          .timeout(const Duration(seconds: apiTimeoutSeconds));
      jsonResponse = returnResponse(response);
    } on SocketException {
      jsonResponse = await _tryFallbackUrl(url, queryParams: queryParams, headers: reqHeaders);
    } on TimeoutException {
      jsonResponse = await _tryFallbackUrl(url, queryParams: queryParams, headers: reqHeaders);
    } catch (e) {
      jsonResponse = await _tryFallbackUrl(url, queryParams: queryParams, headers: reqHeaders);
    }
    return jsonResponse;
  }

  Future<dynamic> _tryFallbackUrl(
    String url, {
    Map<String, String>? queryParams,
    Map<String, String>? headers,
  }) async {
    final fallbackUrl = url.contains('10.0.2.2')
        ? url.replaceAll('10.0.2.2', '127.0.0.1')
        : url.replaceAll('127.0.0.1', '10.0.2.2');
    try {
      final fallbackUri = Uri.parse(fallbackUrl).replace(queryParameters: queryParams);
      final response = await http
          .get(fallbackUri, headers: headers)
          .timeout(const Duration(seconds: apiTimeoutSeconds));
      return returnResponse(response);
    } catch (e) {
      throw FetchDataException('Python Server not running. Run: python3 python_backend/server.py');
    }
  }

  @override
  Future<dynamic> getPostApiResponse(
    String url,
    dynamic data, {
    String? token,
    Map<String, String>? headers,
  }) async {
    dynamic jsonResponse;
    final reqHeaders = _buildHeaders(token: token, customHeaders: headers);

    try {
      final response = await http
          .post(
            Uri.parse(url),
            headers: reqHeaders,
            body: jsonEncode(data),
          )
          .timeout(const Duration(seconds: apiTimeoutSeconds));
      jsonResponse = returnResponse(response);
    } on SocketException {
      throw FetchDataException('No Internet Connection');
    } catch (e) {
      throw FetchDataException('Post Request Error: $e');
    }
    return jsonResponse;
  }

  @override
  Future<dynamic> getMultipartApiResponse(
    String url,
    String filePath,
    Map<String, String> fields, {
    String? token,
    Map<String, String>? headers,
  }) async {
    dynamic jsonResponse;
    final reqHeaders = _buildHeaders(token: token, customHeaders: headers);

    try {
      final request = http.MultipartRequest('POST', Uri.parse(url));
      request.headers.addAll(reqHeaders);
      request.fields.addAll(fields);

      if (filePath.isNotEmpty) {
        request.files.add(await http.MultipartFile.fromPath('avatar', filePath));
      }
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      jsonResponse = returnResponse(response);
    } on SocketException {
      throw FetchDataException('No Internet Connection');
    } catch (e) {
      throw FetchDataException('Multipart Error: $e');
    }
    return jsonResponse;
  }

  dynamic returnResponse(http.Response response) {
    switch (response.statusCode) {
      case 200:
      case 201:
        return jsonDecode(response.body);
      case 400:
        throw BadRequestException(response.body.toString());
      case 401:
      case 403:
        throw UnauthorisedException('Unauthorized Request (401/403): Invalid or missing token');
      case 500:
      default:
        throw FetchDataException(
          'Error occurred while communicating with server with status code : ${response.statusCode}',
        );
    }
  }
}
