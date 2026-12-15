abstract class BaseApiServices {
  Future<dynamic> getGetApiResponse(
    String url, {
    Map<String, String>? queryParams,
    String? token,
    Map<String, String>? headers,
  });

  Future<dynamic> getPostApiResponse(
    String url,
    dynamic data, {
    String? token,
    Map<String, String>? headers,
  });

  Future<dynamic> getMultipartApiResponse(
    String url,
    String filePath,
    Map<String, String> fields, {
    String? token,
    Map<String, String>? headers,
  });
}
