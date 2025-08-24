import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

const String backendBase = "http://192.168.1.9:8000";

class AuthService {
  // Simple in-memory token storage
  static String? _accessToken;
  static String? _tokenType;

  // Store token after login
  static void storeToken(String token, String tokenType) {
    _accessToken = token;
    _tokenType = tokenType;
  }

  // Get stored token
  static String? getToken() {
    return _accessToken;
  }

  // Clear token on logout
  static void clearToken() {
    _accessToken = null;
    _tokenType = null;
  }

  // Get auth headers
  static Map<String, String> getAuthHeaders() {
    final token = getToken();
    if (token == null) {
      throw Exception('No access token found. Please login again.');
    }

    return {
      'Authorization': 'Bearer $token',
    };
  }
}

Future<List<Map<String, dynamic>>> fetchFilesList() async {
  try {
    final headers = AuthService.getAuthHeaders();
    final resp = await http.get(
      Uri.parse('$backendBase/files/'),
      headers: headers,
    );

    if (resp.statusCode == 200) {
      final json = jsonDecode(resp.body);
      return List<Map<String, dynamic>>.from(json['files']);
    } else if (resp.statusCode == 401) {
      throw Exception('Authentication failed. Please login again.');
    } else {
      throw Exception('Failed to load files list: ${resp.statusCode}');
    }
  } catch (e) {
    throw Exception('Failed to load files list: $e');
  }
}

Future<bool> uploadFile(File file) async {
  try {
    final token = AuthService.getToken();
    if (token == null) {
      throw Exception('No access token found. Please login again.');
    }

    var req = http.MultipartRequest('POST', Uri.parse('$backendBase/upload/'));
    req.headers['Authorization'] = 'Bearer $token';
    req.files.add(await http.MultipartFile.fromPath('file', file.path));

    final streamedResponse = await req.send();

    if (streamedResponse.statusCode == 200) {
      return true;
    } else if (streamedResponse.statusCode == 401) {
      throw Exception('Authentication failed. Please login again.');
    } else {
      throw Exception('Upload failed: ${streamedResponse.statusCode}');
    }
  } catch (e) {
    throw Exception('Upload failed: $e');
  }
}

Future<File> downloadFile(String filename) async {
  try {
    final headers = AuthService.getAuthHeaders();
    final dir = await getApplicationDocumentsDirectory();
    final localPath = '${dir.path}/$filename';

    final resp = await http.get(
      Uri.parse('$backendBase/view/$filename'),
      headers: headers,
    );

    if (resp.statusCode == 200) {
      final file = File(localPath);
      await file.writeAsBytes(resp.bodyBytes);
      return file;
    } else if (resp.statusCode == 401) {
      throw Exception('Authentication failed. Please login again.');
    } else if (resp.statusCode == 404) {
      throw Exception('File not found');
    } else {
      throw Exception('Download failed: ${resp.statusCode}');
    }
  } catch (e) {
    throw Exception('Download failed: $e');
  }
}
