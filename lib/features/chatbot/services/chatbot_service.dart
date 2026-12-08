import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/network/api_config.dart';
import '../../auth/services/auth_service.dart';
import '../models/chat_message.dart';

class ChatbotService {
  static Future<ChatMessage> sendMessage(List<ChatMessage> messages) async {
    String? token = await AuthService.ensureValidToken();

    if (token == null || token.isEmpty) {
      throw Exception('Sesi login tidak ditemukan. Silakan login kembali.');
    }

    Future<http.Response> postWith(String authToken) {
      return http
          .post(
            Uri.parse(ApiConfig.chatbotAsk),
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $authToken',
            },
            body: jsonEncode({
              'messages': messages.map((message) => message.toJson()).toList(),
            }),
          )
          .timeout(const Duration(seconds: 60));
    }

    var response = await postWith(token);
    if (response.statusCode == 401) {
      final refreshed = await AuthService.refreshSessionToken();
      if (refreshed != null && refreshed.isNotEmpty) {
        response = await postWith(refreshed);
      }
    }

    Map<String, dynamic> data;
    try {
      data = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      throw Exception('Respons server tidak valid.');
    }

    if (response.statusCode == 200 && data['status'] == 'success') {
      final result = data['data'];

      if (result is Map<String, dynamic>) {
        final content = result['content']?.toString() ?? '';
        if (content.isNotEmpty) {
          return ChatMessage(
            role: result['role']?.toString() ?? 'assistant',
            content: content,
          );
        }
      }

      throw Exception('Respons chatbot tidak valid.');
    }

    if (response.statusCode == 401) {
      throw Exception('Sesi login berakhir. Silakan login kembali.');
    }

    throw Exception(
      data['message']?.toString() ?? 'Gagal memproses pesan.',
    );
  }
}
