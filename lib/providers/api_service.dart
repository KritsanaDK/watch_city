import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../utils/secure_storage_keys.dart';
import '../utils/secure_storage_util.dart';

/// ----------------------------
/// App State
/// ----------------------------
class AppState extends ChangeNotifier {
  bool issueReport = false;
}

/// ----------------------------
/// API Service
/// ----------------------------
enum HttpMethod { get, post, put, delete }

class ApiService {
  ApiService._();

  static final http.Client _client = http.Client();
  static const Duration _timeout = Duration(seconds: 30);

  /// ----------------------------
  /// Base URL
  /// ----------------------------
  static String get _baseUrl {
    final base = dotenv.env['API_HOST']?.trim();
    if (base == null || base.isEmpty) {
      throw Exception('API_HOST not set in environment');
    }
    return base;
  }

  /// ----------------------------
  /// Build URI
  /// ----------------------------
  static Uri _buildUri(String path, {Map<String, dynamic>? query}) {
    return Uri.parse(
      '$_baseUrl$path',
    ).replace(queryParameters: query?.map((k, v) => MapEntry(k, v.toString())));
  }

  /// ----------------------------
  /// Headers
  /// ----------------------------
  static Map<String, String> _headers({String? rawCookie}) => {
    HttpHeaders.acceptHeader: '*/*',
    HttpHeaders.contentTypeHeader: 'application/json',
    if (rawCookie != null && rawCookie.isNotEmpty)
      HttpHeaders.cookieHeader: rawCookie,
  };

  /// ----------------------------
  /// Cookie Parser
  /// ----------------------------
  static Map<String, String> _parseCookies(String? rawCookie) {
    if (rawCookie == null || rawCookie.isEmpty) return {};

    final cookies = <String, String>{};
    final cookieParts = rawCookie.split(RegExp(r', (?=[^;,]+=)'));

    for (final part in cookieParts) {
      final pair = part.split(';').first;
      final index = pair.indexOf('=');
      if (index == -1) continue;

      final key = pair.substring(0, index).trim();
      final value = pair.substring(index + 1).trim();
      cookies[key] = value;
    }

    return cookies;
  }

  /// ----------------------------
  /// Core Request Handler
  /// ----------------------------
  static Future<Map<String, dynamic>> _request(
    HttpMethod method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, dynamic>? query,
    String? rawCookie,
  }) async {
    final uri = _buildUri(path, query: query);
    final headers = _headers(rawCookie: rawCookie);

    try {
      late http.Response response;

      switch (method) {
        case HttpMethod.get:
          response = await _client.get(uri, headers: headers).timeout(_timeout);
          break;

        case HttpMethod.post:
          response = await _client
              .post(
                uri,
                headers: headers,
                body: body == null ? null : jsonEncode(body),
              )
              .timeout(_timeout);
          break;

        case HttpMethod.put:
          response = await _client
              .put(
                uri,
                headers: headers,
                body: body == null ? null : jsonEncode(body),
              )
              .timeout(_timeout);
          break;

        case HttpMethod.delete:
          response = await _client
              .delete(
                uri,
                headers: headers,
                body: body == null ? null : jsonEncode(body),
              )
              .timeout(_timeout);
          break;
      }

      return _handleResponse(response);
    } on SocketException catch (e) {
      throw HttpException('Network error: $e');
    } on TimeoutException {
      throw HttpException('Request timed out');
    } on http.ClientException catch (e) {
      throw HttpException('HTTP client error: $e');
    }
  }

  /// ----------------------------
  /// Public APIs
  /// ----------------------------
  static Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? query,
    String? rawCookie,
  }) => _request(HttpMethod.get, path, query: query, rawCookie: rawCookie);

  static Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
    String? rawCookie,
  }) => _request(HttpMethod.post, path, body: body, rawCookie: rawCookie);

  static Future<Map<String, dynamic>> put(
    String path, {
    Map<String, dynamic>? body,
    String? rawCookie,
  }) => _request(HttpMethod.put, path, body: body, rawCookie: rawCookie);

  static Future<Map<String, dynamic>> delete(
    String path, {
    Map<String, dynamic>? body,
    String? rawCookie,
  }) => _request(HttpMethod.delete, path, body: body, rawCookie: rawCookie);

  /// ----------------------------
  /// Response Handler
  /// ----------------------------
  static Map<String, dynamic> _handleResponse(http.Response response) {
    final rawSetCookie = response.headers['set-cookie'];

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return {
        'data': response.body.isEmpty ? null : jsonDecode(response.body),
        'cookies': _parseCookies(rawSetCookie),
        'rawCookie': rawSetCookie ?? '',
        'statusCode': response.statusCode,
      };
    }

    throw HttpException(
      'Request failed: ${response.statusCode} - '
      '${response.body.isNotEmpty ? response.body : response.reasonPhrase}',
    );
  }

  /// ----------------------------
  /// Business APIs
  /// ----------------------------

  static Future<Map<String, dynamic>> signupUser(Map<String, dynamic> payload) {
    return post('/api/v1/user/sign-up', body: payload);
  }

  static Future<Map<String, dynamic>> signupOfficer(
    Map<String, dynamic> payload,
  ) {
    return post('/api/v1/officer/sign-up', body: payload);
  }

  static Future<Map<String, dynamic>> updateProfile(
    Map<String, dynamic> payload,
  ) async {
    dynamic cookie = await SecureStorageUtil.readString(
      SecureStorageKeys.accessToken,
    );

    return put(
      '/api/v1/user',
      body: payload,
      rawCookie: 'better-auth.session_token=' + cookie,
    );
  }

  static Future<Map<String, dynamic>> signin(String userName, String password) {
    return post(
      '/api/v1/user/sign-in',
      body: {'emailOrUsername': userName, 'password': password},
    );
  }

  static Future<Map<String, dynamic>> me(String cookie) {
    return get('/api/v1/user/me', rawCookie: cookie);
  }

  static Future<dynamic> signout() async {
    dynamic cookie = await SecureStorageUtil.readString(
      SecureStorageKeys.accessToken,
    );

    await post(
      '/api/v1/user/logout',
      rawCookie: 'better-auth.session_token=' + cookie,
    );
  }

  static Future<Map<String, dynamic>> securityQuestionLists({
    String? rawCookie,
  }) {
    return get('/api/v1/security-question/lists');
  }

  static Future<Map<String, dynamic>> forgotPasswordInitiate(
    Map<String, dynamic> payload,
  ) {
    return post('/api/v1/user/forgot-password/initiate', body: payload);
  }

  static Future<Map<String, dynamic>> forgotPasswordVerify(
    Map<String, dynamic> payload,
  ) {
    return post('/api/v1/user/forgot-password/verify', body: payload);
  }

  static Future<Map<String, dynamic>> forgotPasswordReset(
    Map<String, dynamic> payload,
  ) {
    return post('/api/v1/user/forgot-password/reset', body: payload);
  }

  static Future<Map<String, dynamic>> changePassword(
    Map<String, dynamic> payload,
  ) async {
    dynamic cookie = await SecureStorageUtil.readString(
      SecureStorageKeys.accessToken,
    );

    return post(
      '/api/v1/user/change-password',
      body: payload,
      rawCookie: 'better-auth.session_token=' + cookie,
    );
  }

  static Future<Map<String, dynamic>> getCountries() async {
    return get('/api/v1/countries/lists');
  }

  static Future<Map<String, dynamic>> getIncidentsMap(String parameters) async {
    dynamic cookie = await SecureStorageUtil.readString(
      SecureStorageKeys.accessToken,
    );

    return get(
      '/api/v1/incidents/map/${parameters}',
      rawCookie: 'better-auth.session_token=' + cookie,
    );
  }

  static Future<Map<String, dynamic>> getIncidentsList(
    String parameters,
  ) async {
    dynamic cookie = await SecureStorageUtil.readString(
      SecureStorageKeys.accessToken,
    );

    return get(
      '/api/v1/incidents/lists/${parameters}',
      rawCookie: 'better-auth.session_token=' + cookie,
    );
  }

  static Future<Map<String, dynamic>> getIncidentCategoriesLists() async {
    dynamic cookie = await SecureStorageUtil.readString(
      SecureStorageKeys.accessToken,
    );

    return get(
      '/api/v1/incident-categories/lists',
      rawCookie: 'better-auth.session_token=' + cookie,
    );
  }

  static Future<Map<String, dynamic>> getIncidentTypeLists() async {
    dynamic cookie = await SecureStorageUtil.readString(
      SecureStorageKeys.accessToken,
    );

    return get(
      '/api/v1/incident-types/lists',
      rawCookie: 'better-auth.session_token=' + cookie,
    );
  }

  static Future<Map<String, dynamic>> secretCodeVerify(String code) async {
    return post('/api/v1/secret-code/verify', body: {"code": code});
  }

  static Future<Map<String, dynamic>> incidentsBase64(
    Map<String, dynamic> payload,
  ) async {
    dynamic cookie = await SecureStorageUtil.readString(
      SecureStorageKeys.accessToken,
    );

    return post(
      '/api/v1/incidents/base64',
      body: payload,
      rawCookie: 'better-auth.session_token=' + cookie,
    );
  }

  static Future<Map<String, dynamic>> incidentDeleteImage(String id) async {
    dynamic cookie = await SecureStorageUtil.readString(
      SecureStorageKeys.accessToken,
    );

    return delete(
      '/api/v1/incident-images/${id}',
      rawCookie: 'better-auth.session_token=' + cookie,
    );
  }

  static Future<Map<String, dynamic>> updateIncidentsBase64(
    String id,
    Map<String, dynamic> payload,
  ) async {
    dynamic cookie = await SecureStorageUtil.readString(
      SecureStorageKeys.accessToken,
    );

    return put(
      '/api/v1/incidents/${id}/base64',
      body: payload,
      rawCookie: 'better-auth.session_token=' + cookie,
    );
  }

  static Future<Map<String, dynamic>> incidentAssignments(
    Map<String, dynamic> payload,
  ) async {
    dynamic cookie = await SecureStorageUtil.readString(
      SecureStorageKeys.accessToken,
    );

    return put(
      '/api/v1/incident-assignments/',
      body: payload,
      rawCookie: 'better-auth.session_token=' + cookie,
    );
  }

  static Future<Map<String, dynamic>> officerProfile(
    Map<String, dynamic> payload,
  ) async {
    dynamic cookie = await SecureStorageUtil.readString(
      SecureStorageKeys.accessToken,
    );

    return put(
      '/api/v1/user/officer/profile',
      body: payload,
      rawCookie: 'better-auth.session_token=' + cookie,
    );
  }

  static Future<Map<String, dynamic>> getIncidents(String id) async {
    dynamic cookie = await SecureStorageUtil.readString(
      SecureStorageKeys.accessToken,
    );

    return get(
      '/api/v1/incidents/${id}',
      rawCookie: 'better-auth.session_token=' + cookie,
    );
  }

  static Future<File> imageUrlToFile(String imageUrl) async {
    // download image
    final response = await http.get(Uri.parse(imageUrl));
    final Uint8List bytes = response.bodyBytes;

    // get temp directory
    final Directory tempDir = await getTemporaryDirectory();
    final String filePath =
        '${tempDir.path}/${DateTime.now().millisecondsSinceEpoch}.jpg';

    // write file
    final File file = File(filePath);
    await file.writeAsBytes(bytes);

    return file;
  }

  static Future<Map<String, dynamic>> cancelIncidents(
    String id,
    Map<String, dynamic> payload,
  ) async {
    dynamic cookie = await SecureStorageUtil.readString(
      SecureStorageKeys.accessToken,
    );

    return put(
      '/api/v1/incidents/${id}/base64',
      body: payload,
      rawCookie: 'better-auth.session_token=' + cookie,
    );
  }

  static Future<Map<String, dynamic>> pushToken(String token) async {
    dynamic cookie = await SecureStorageUtil.readString(
      SecureStorageKeys.accessToken,
    );
    return put(
      '/api/v1/user/push-token',
      body: {'pushToken': token},
      rawCookie: 'better-auth.session_token=' + cookie,
    );
  }

  /// ----------------------------
  /// Dispose
  /// ----------------------------
  static void dispose() {
    _client.close();
  }
}
