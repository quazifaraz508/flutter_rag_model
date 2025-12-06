import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http/http.dart';
import '../models/pdf_document.dart';

class ApiService {
  // baseUrl can be changed here
  final String _baseUrl = 'https://jvg35lf3-8000.inc1.devtunnels.ms/api';

  // --- Auth & PDFs ---

  Future<Map<String, String>> _getAuthHeaders(String username, String password) async {
    String basicAuth = 'Basic ' + base64Encode(utf8.encode('$username:$password'));
    return {'Authorization': basicAuth};
  }

  Future<List<PDFDocument>> fetchPDFs(String username, String password) async {
    try {
      final headers = await _getAuthHeaders(username, password);
      final response = await http.get(Uri.parse('$_baseUrl/list-pdfs/'), headers: headers);

      if (response.statusCode == 200) {
        List<dynamic> jsonList = jsonDecode(response.body);
        return jsonList.map((json) => PDFDocument.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load PDFs: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching PDFs: $e');
    }
  }

  Future<void> uploadPDF(File file, String username, String password) async {
    try {
      final headers = await _getAuthHeaders(username, password);
      var request = http.MultipartRequest('POST', Uri.parse('$_baseUrl/add-pdf/'));
      request.headers.addAll(headers);
      
      // Add file
      request.files.add(await http.MultipartFile.fromPath(
        'file', 
        file.path,
        filename: file.path.split('/').last // Ensure filename is sent
      ));
      
      // Add title (using filename as title for simplicity, matches React logic partly)
      request.fields['title'] = file.path.split('/').last;

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode != 201) {
         throw Exception('Failed to upload PDF: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error uploading PDF: $e');
    }
  }

  // --- Chat Stream ---

  // Returns a Stream of raw string chunks (NDJSON lines or parts of lines)
  Stream<String> searchStream(String query, List<Map<String, String>> history) async* {
    final client = http.Client();
    try {
      final request = http.Request('POST', Uri.parse('$_baseUrl/search/'));
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode({
        'query': query,
        'history': history,
      });

      final response = await client.send(request);

      if (response.statusCode == 200) {
        // Stream the response
        yield* response.stream.transform(utf8.decoder);
      } else {
        throw Exception('Failed to connect to search API: ${response.statusCode}');
      }
    } catch (e) {
      client.close();
      throw e;
    }
    // Note: ensure client is closed when stream is done if using a persistent client, 
    // but here we create one per request for simplicity in management or use a global one.
    // For a stream, the client keeps connection open. We can close it when subscription is cancelled?
    // In simple http, client.send returns a StreamedResponse.
  }
}
