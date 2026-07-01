import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../models/category.dart';
import '../models/transaction.dart';

class ApiService {
  void Function()? onUnauthorized;

  Never _handleError(http.Response response, String defaultMessage) {
    if (response.statusCode == 401) {
      onUnauthorized?.call();
      throw Exception('Sesi telah berakhir. Silakan login kembali.');
    }
    throw Exception(defaultMessage);
  }

  // Gunakan 10.0.2.2 untuk emulator Android, localhost untuk web/desktop
  static const String baseUrl = 'http://10.217.202.21:8000/api';

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  Future<void> removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }

  Map<String, String> _headers({String? token}) {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // ==================== AUTH ====================

  Future<Map<String, dynamic>> register(
      String name, String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/register'),
      headers: _headers(),
      body: jsonEncode({
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': password,
      }),
    );

    final data = jsonDecode(response.body);
    if (response.statusCode == 201) {
      await saveToken(data['token']);
      print('=== JWT TOKEN (REGISTER) ===');
      print(data['token']);
      print('=============================');
      return {'success': true, 'user': UserModel.fromJson(data['user'])};
    }
    return {
      'success': false,
      'message': data['message'] ?? 'Register gagal'
    };
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: _headers(),
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    final data = jsonDecode(response.body);
    if (response.statusCode == 200 && data['success'] == true) {
      await saveToken(data['token']);
      print('=== JWT TOKEN (LOGIN) ===');
      print(data['token']);
      print('==========================');
      return {'success': true, 'user': UserModel.fromJson(data['user'])};
    }
    return {'success': false, 'message': data['message'] ?? 'Login gagal'};
  }

  Future<void> logout() async {
    final token = await getToken();
    try {
      await http.post(
        Uri.parse('$baseUrl/logout'),
        headers: _headers(token: token),
      );
    } catch (_) {}
    await removeToken();
  }

  Future<UserModel?> me() async {
    final token = await getToken();
    if (token == null) return null;

    final response = await http.get(
      Uri.parse('$baseUrl/me'),
      headers: _headers(token: token),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return UserModel.fromJson(data['user']);
    }
    return null;
  }

  // ==================== CATEGORIES ====================

  Future<List<CategoryModel>> getCategories() async {
    final token = await getToken();
    final response = await http.get(
      Uri.parse('$baseUrl/categories'),
      headers: _headers(token: token),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final list = data['data'] as List;
      return list.map((e) => CategoryModel.fromJson(e)).toList();
    }
    _handleError(response, 'Gagal memuat kategori');
  }

  Future<CategoryModel> createCategory(CategoryModel category) async {
    final token = await getToken();
    final response = await http.post(
      Uri.parse('$baseUrl/categories'),
      headers: _headers(token: token),
      body: jsonEncode(category.toJson()),
    );

    if (response.statusCode == 201) {
      final data = jsonDecode(response.body);
      return CategoryModel.fromJson(data['data']);
    }
    _handleError(response, 'Gagal menambah kategori');
  }

  Future<CategoryModel> updateCategory(int id, CategoryModel category) async {
    final token = await getToken();
    final response = await http.put(
      Uri.parse('$baseUrl/categories/$id'),
      headers: _headers(token: token),
      body: jsonEncode(category.toJson()),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return CategoryModel.fromJson(data['data']);
    }
    _handleError(response, 'Gagal mengupdate kategori');
  }

  Future<void> deleteCategory(int id) async {
    final token = await getToken();
    final response = await http.delete(
      Uri.parse('$baseUrl/categories/$id'),
      headers: _headers(token: token),
    );

    if (response.statusCode != 200) {
      _handleError(response, 'Gagal menghapus kategori');
    }
  }

  // ==================== TRANSACTIONS ====================

  Future<List<TransactionModel>> getTransactions() async {
    final token = await getToken();
    final response = await http.get(
      Uri.parse('$baseUrl/transactions'),
      headers: _headers(token: token),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final list = data['data'] as List;
      return list.map((e) => TransactionModel.fromJson(e)).toList();
    }
    _handleError(response, 'Gagal memuat transaksi');
  }

  Future<TransactionModel> createTransaction(
      TransactionModel transaction) async {
    final token = await getToken();
    final response = await http.post(
      Uri.parse('$baseUrl/transactions'),
      headers: _headers(token: token),
      body: jsonEncode(transaction.toJson()),
    );

    if (response.statusCode == 201) {
      final data = jsonDecode(response.body);
      return TransactionModel.fromJson(data['data']);
    }
    _handleError(response, 'Gagal menambah transaksi');
  }

  Future<TransactionModel> updateTransaction(
      int id, TransactionModel transaction) async {
    final token = await getToken();
    final response = await http.put(
      Uri.parse('$baseUrl/transactions/$id'),
      headers: _headers(token: token),
      body: jsonEncode(transaction.toJson()),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return TransactionModel.fromJson(data['data']);
    }
    _handleError(response, 'Gagal mengupdate transaksi');
  }

  Future<void> deleteTransaction(int id) async {
    final token = await getToken();
    final response = await http.delete(
      Uri.parse('$baseUrl/transactions/$id'),
      headers: _headers(token: token),
    );

    if (response.statusCode != 200) {
      _handleError(response, 'Gagal menghapus transaksi');
    }
  }

  Future<Map<String, double>> getSummary() async {
    final token = await getToken();
    final response = await http.get(
      Uri.parse('$baseUrl/transactions-summary'),
      headers: _headers(token: token),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final summary = data['data'];
      return {
        'total_income': (summary['total_income'] as num).toDouble(),
        'total_expense': (summary['total_expense'] as num).toDouble(),
        'balance': (summary['balance'] as num).toDouble(),
      };
    }
    _handleError(response, 'Gagal memuat ringkasan');
  }
}
