import 'dart:convert';

import 'package:http/http.dart' as http;

import '../products/product_model.dart';

class ChatTurn {
  const ChatTurn({
    required this.role,
    required this.content,
  });

  final String role;
  final String content;

  Map<String, String> toJson() => {
        'role': role,
        'content': content,
      };
}

class RealtimeAIService {
  RealtimeAIService({http.Client? client}) : _client = client ?? http.Client();

  static const _apiKey = String.fromEnvironment('OPENAI_API_KEY');
  static const _model =
      String.fromEnvironment('OPENAI_MODEL', defaultValue: 'gpt-4.1-mini');
  static const _baseUrl = String.fromEnvironment(
    'OPENAI_BASE_URL',
    defaultValue: 'https://api.openai.com',
  );

  final http.Client _client;

  bool get isConfigured => _apiKey.trim().isNotEmpty;

  Stream<String> streamAnswer({
    required List<ChatTurn> history,
    Product? selectedProduct,
  }) async* {
    if (!isConfigured) {
      throw Exception(
        'Missing OPENAI_API_KEY. Run with --dart-define=OPENAI_API_KEY=your_key',
      );
    }

    final context = selectedProduct == null
        ? 'No product selected.'
        : 'User is browsing "${selectedProduct.name}" in category "${selectedProduct.category ?? 'General'}" priced at Rs ${selectedProduct.price.toStringAsFixed(2)}.';

    final request = http.Request(
      'POST',
      Uri.parse('$_baseUrl/v1/chat/completions'),
    )
      ..headers['Authorization'] = 'Bearer $_apiKey'
      ..headers['Content-Type'] = 'application/json'
      ..body = jsonEncode({
        'model': _model,
        'stream': true,
        'temperature': 0.7,
        'messages': [
          {
            'role': 'system',
            'content':
                'You are ShopSphere AI assistant. Answer any user question across domains with clear and concise responses. '
                    'If the question is shopping-related, include practical recommendations. '
                    'When uncertain, say so instead of fabricating.',
          },
          {
            'role': 'system',
            'content': 'Product context: $context',
          },
          ...history.map((e) => e.toJson()),
        ],
      });

    final response = await _client.send(request);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final body = await response.stream.bytesToString();
      throw Exception('AI request failed (${response.statusCode}): $body');
    }

    final lines = response.stream.transform(utf8.decoder).transform(
          const LineSplitter(),
        );

    await for (final line in lines) {
      if (!line.startsWith('data:')) {
        continue;
      }
      final jsonText = line.substring(5).trim();
      if (jsonText.isEmpty || jsonText == '[DONE]') {
        continue;
      }

      final payload = jsonDecode(jsonText) as Map<String, dynamic>;
      final choices = payload['choices'];
      if (choices is! List || choices.isEmpty) {
        continue;
      }

      final first = choices.first;
      if (first is! Map<String, dynamic>) {
        continue;
      }

      final delta = first['delta'];
      if (delta is! Map<String, dynamic>) {
        continue;
      }

      final content = delta['content'];
      if (content is String && content.isNotEmpty) {
        yield content;
      }
    }
  }

  void dispose() {
    _client.close();
  }
}
