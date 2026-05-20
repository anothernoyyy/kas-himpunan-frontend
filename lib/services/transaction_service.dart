import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';

class TransactionService {
  // Base URLs for API and public storage
  static const String baseUrl = 'http://localhost:8000';
  static const String apiUrl = 'http://localhost:8000/api';

  /// Get authorization header with Bearer token for JSON requests
  Future<Map<String, String>> _getAuthHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please login again.');
    }

    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  /// Get authorization header for multipart requests (without Content-Type)
  Future<Map<String, String>> _getMultipartHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please login again.');
    }

    return {'Accept': 'application/json', 'Authorization': 'Bearer $token'};
  }

  /// Get full storage URL for image display (via API for CORS support)
  static String getImageUrl(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) {
      return '';
    }
    // Use API endpoint for CORS-enabled access
    return '$apiUrl/storage/$imagePath';
  }

  /// Load image as bytes from URL
  static Future<Uint8List> loadImageBytes(String? imagePath) async {
    if (imagePath == null || imagePath.isEmpty) {
      throw Exception('Image path is empty');
    }

    final url = getImageUrl(imagePath);
    print('Loading image from: $url');

    try {
      final response = await http
          .get(Uri.parse(url))
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () => throw Exception('Image load timeout'),
          );

      print('Image response status: ${response.statusCode}');
      print('Image URL: $url');

      if (response.statusCode == 200) {
        print('Image loaded successfully: ${response.bodyBytes.length} bytes');
        return response.bodyBytes;
      } else {
        throw Exception('Failed to load image: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('Error loading image: $e');
      rethrow;
    }
  }

  /// Fetch all transactions
  Future<List<Map<String, dynamic>>> fetchTransactions() async {
    try {
      final headers = await _getAuthHeaders();

      print('DEBUG: Fetching transactions from $apiUrl/transactions');
      print(
        'DEBUG: Authorization header present: ${headers.containsKey('Authorization')}',
      );

      final response = await http
          .get(Uri.parse('$apiUrl/transactions'), headers: headers)
          .timeout(const Duration(seconds: 10));

      print('DEBUG: Response status: ${response.statusCode}');
      print('DEBUG: Response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);

        // Handle the flattened data structure from the controller
        final transactionsList = responseData['data'] as List?;

        if (transactionsList == null) {
          print('DEBUG: No transactions data in response');
          return [];
        }

        return List<Map<String, dynamic>>.from(transactionsList);
      } else if (response.statusCode == 401) {
        throw Exception(
          'Unauthorized. Your session may have expired. Please login again.',
        );
      } else if (response.statusCode == 403) {
        throw Exception(
          'Forbidden. You do not have permission to access transactions.',
        );
      } else if (response.statusCode == 404) {
        throw Exception('Transactions endpoint not found.');
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(
          "Server error: ${errorData['message'] ?? 'Unknown error (${response.statusCode})'}",
        );
      }
    } on http.ClientException catch (e) {
      throw Exception(
        'Network error: $e. Make sure the server is running at $apiUrl',
      );
    } catch (e) {
      throw Exception('Error fetching transactions: $e');
    }
  }

  /// Create a new transaction
  Future<Map<String, dynamic>> createTransaction({
    required int userId,
    required String type, // 'in' or 'out'
    required double amount,
    required String category,
    String? description,
    XFile? receiptImageFile,
  }) async {
    try {
      // If no image, use simple JSON POST
      if (receiptImageFile == null) {
        return await _createTransactionWithoutImage(
          userId: userId,
          type: type,
          amount: amount,
          category: category,
          description: description,
        );
      }

      // If on web, use base64 encoding (MultipartFile doesn't work reliably on web)
      if (kIsWeb) {
        return await _createTransactionWithImageBase64(
          userId: userId,
          type: type,
          amount: amount,
          category: category,
          description: description,
          receiptImageFile: receiptImageFile,
        );
      }

      // On mobile, use MultipartRequest
      return await _createTransactionWithImageMultipart(
        userId: userId,
        type: type,
        amount: amount,
        category: category,
        description: description,
        receiptImageFile: receiptImageFile,
      );
    } catch (e) {
      throw Exception('Error creating transaction: $e');
    }
  }

  /// Create transaction without image using JSON POST
  Future<Map<String, dynamic>> _createTransactionWithoutImage({
    required int userId,
    required String type,
    required double amount,
    required String category,
    String? description,
  }) async {
    try {
      final headers = await _getAuthHeaders();

      final body = {
        'user_id': userId,
        'type': type,
        'amount': amount,
        'category': category,
        if (description != null && description.isNotEmpty)
          'description': description,
      };

      final response = await http.post(
        Uri.parse('$apiUrl/transactions'),
        headers: headers,
        body: jsonEncode(body),
      );

      print(
        'DEBUG: Create transaction (no image) status: ${response.statusCode}',
      );
      print('DEBUG: Response body: ${response.body}');

      if (response.statusCode == 201) {
        final responseData = jsonDecode(response.body);
        return responseData['data'];
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized. Please login again.');
      } else if (response.statusCode == 403) {
        throw Exception(
          'Forbidden. You do not have permission to create transactions.',
        );
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to create transaction');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Create transaction with image as base64 (for web)
  Future<Map<String, dynamic>> _createTransactionWithImageBase64({
    required int userId,
    required String type,
    required double amount,
    required String category,
    String? description,
    required XFile receiptImageFile,
  }) async {
    try {
      final headers = await _getAuthHeaders();

      // Read image as bytes and convert to base64
      final bytes = await receiptImageFile.readAsBytes();
      final base64Image = base64Encode(bytes);

      final body = {
        'user_id': userId,
        'type': type,
        'amount': amount,
        'category': category,
        if (description != null && description.isNotEmpty)
          'description': description,
        'receipt_image_base64': base64Image,
        'receipt_image_filename': receiptImageFile.name,
      };

      final response = await http.post(
        Uri.parse('$apiUrl/transactions'),
        headers: headers,
        body: jsonEncode(body),
      );

      print(
        'DEBUG: Create transaction (web with image) status: ${response.statusCode}',
      );
      print('DEBUG: Response body: ${response.body}');

      if (response.statusCode == 201) {
        final responseData = jsonDecode(response.body);
        return responseData['data'];
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized. Please login again.');
      } else if (response.statusCode == 403) {
        throw Exception(
          'Forbidden. You do not have permission to create transactions.',
        );
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to create transaction');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Create transaction with multipart file upload (for mobile)
  Future<Map<String, dynamic>> _createTransactionWithImageMultipart({
    required int userId,
    required String type,
    required double amount,
    required String category,
    String? description,
    required XFile receiptImageFile,
  }) async {
    try {
      final headers = await _getMultipartHeaders();

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$apiUrl/transactions'),
      );

      // Add headers
      request.headers.addAll(headers);

      // Add fields
      request.fields['user_id'] = userId.toString();
      request.fields['type'] = type;
      request.fields['amount'] = amount.toString();
      request.fields['category'] = category;
      if (description != null && description.isNotEmpty) {
        request.fields['description'] = description;
      }

      // Add receipt image
      final bytes = await receiptImageFile.readAsBytes();
      final file = http.MultipartFile.fromBytes(
        'receipt_image',
        bytes,
        filename: receiptImageFile.name,
      );
      request.files.add(file);

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      print(
        'DEBUG: Create transaction (mobile with image) status: ${response.statusCode}',
      );
      print('DEBUG: Response body: ${response.body}');

      if (response.statusCode == 201) {
        final responseData = jsonDecode(response.body);
        return responseData['data'];
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized. Please login again.');
      } else if (response.statusCode == 403) {
        throw Exception(
          'Forbidden. You do not have permission to create transactions.',
        );
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to create transaction');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Calculate total balance from transactions
  /// Only includes transactions with status 'approved'
  /// Ignores transactions with status 'waiting' or 'rejected'
  double calculateBalance(List<Map<String, dynamic>> transactions) {
    double balance = 0;

    for (var transaction in transactions) {
      final type = transaction['type'];
      final amount = double.parse(transaction['amount'].toString());
      final status = transaction['status']?.toString() ?? 'pending';

      // Only count approved transactions
      if (status != 'approved') {
        continue;
      }

      if (type == 'in') {
        balance += amount;
      } else if (type == 'out') {
        balance -= amount;
      }
    }

    return balance;
  }

  /// Format currency
  String formatCurrency(double amount) {
    return 'Rp ${amount.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}';
  }

  /// Approve a transaction
  Future<Map<String, dynamic>> approveTransaction(int transactionId) async {
    try {
      final headers = await _getAuthHeaders();

      final response = await http
          .patch(
            Uri.parse('$apiUrl/transactions/$transactionId/status'),
            headers: headers,
            body: jsonEncode({'status': 'approved'}),
          )
          .timeout(const Duration(seconds: 10));

      print('DEBUG: Approve response status: ${response.statusCode}');
      print('DEBUG: Approve response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return responseData['data'] ?? {};
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized. Please login again.');
      } else if (response.statusCode == 403) {
        throw Exception('You do not have permission to approve transactions.');
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(
          "Failed to approve transaction: ${errorData['message'] ?? 'Unknown error'}",
        );
      }
    } catch (e) {
      throw Exception('Error approving transaction: $e');
    }
  }

  /// Reject a transaction
  Future<Map<String, dynamic>> rejectTransaction(
    int transactionId,
    String? rejectionNote,
  ) async {
    try {
      final headers = await _getAuthHeaders();

      final body = {
        'status': 'rejected',
        if (rejectionNote != null && rejectionNote.isNotEmpty)
          'rejection_note': rejectionNote,
      };

      final response = await http
          .patch(
            Uri.parse('$apiUrl/transactions/$transactionId/status'),
            headers: headers,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));

      print('DEBUG: Reject response status: ${response.statusCode}');
      print('DEBUG: Reject response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return responseData['data'] ?? {};
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized. Please login again.');
      } else if (response.statusCode == 403) {
        throw Exception('You do not have permission to reject transactions.');
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(
          "Failed to reject transaction: ${errorData['message'] ?? 'Unknown error'}",
        );
      }
    } catch (e) {
      throw Exception('Error rejecting transaction: $e');
    }
  }
}
