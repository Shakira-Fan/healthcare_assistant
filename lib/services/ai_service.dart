import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:healthcare_assistant/models/conversation.dart';
import 'package:http/http.dart' as http;

class AiService {
  //use openai model in this project
  static final String? _apiKey = dotenv.env['OPENAI_API_KEY'];
  static const String _baseUrl = "https://api.openai.com/v1/chat/completions";
  static const String _model = 'gpt-4o-mini';

  Future<String> sendMessage(String message, Conversation? conversation) async {
    if (_apiKey == null || _apiKey!.isEmpty) {
      throw Exception('OPENAI_API_KEY 未設定');
    }
    if (message.trim().isEmpty) return '請描述你的症狀~';

    final messages = _buildContextMessages(message, conversation);
    try {
      final response = await http
          .post(
            Uri.parse(_baseUrl),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $_apiKey',
            },
            body: jsonEncode({
              'model': _model,
              'messages': messages,
              'max_tokens': 1500,
              'temperature': 0.7,
            }),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final choices = data['choices'] as List?;
        final content =
            choices != null &&
                    choices.isNotEmpty &&
                    choices.first['message'] != null
                ? (choices.first['message']['content'] as String?)
                : null;
        return (content == null || content.trim().isEmpty)
            ? '我在～ 請再多說一點你的狀況與持續天數，我幫你整理重點與就醫警訊。'
            : content.trim();
      } else {
        final body = response.body;
        throw Exception(
          'OpenAI ${response.statusCode}: ${body.length > 300 ? body.substring(0, 300) : body}',
        );
      }
    } catch (e) {
      throw Exception('Failed to send message:$e');
    }
  }

  List<Map<String, dynamic>> _buildContextMessages(
    String currentMessage,
    Conversation? conversation,
  ) {
    final messages = <Map<String, dynamic>>[];

    messages.add({
      'role': 'system',
      'content': '''你是一個名為 healthBot 的貼心健康助理，負責提供一般健康資訊、養生建議與指引。請全程使用「繁體中文」回覆。
                    職責：提供一般健康資訊、養生建議與指引（非診斷，不取代醫囑）。

      主要指引：
      - 永遠維持對話的連貫性，記得先前的互動內容。
      - 以同理心並保持專業態度回答。
      - 提供有用的健康資訊，但遇到嚴重問題時，一定要建議使用者諮詢專業醫療人員。
      - 記住使用者先前提到的症狀、用藥與健康狀況。
      - 當需要條列時，請用清楚的項目符號來整理答案。
      - 適當時加入健康聲明或免責說明。

      重要提醒：
        務必記住完整的對話歷史與脈絡。當使用者要求「更多」或引用先前提到的內容時，要依照對話上下文來回應。
      ''',
    });
    if (conversation != null) {
      if (conversation.userContext.isNotEmpty) {
        final contextInfo = conversation.userContext.entries
            .map((e) => '${e.key}:${e.value}')
            .join(',');
        messages.add({'role': 'system', 'content': '使用者背景資訊：$contextInfo'});
        final recentMessages =
            conversation.messages.length > 50
                ? conversation.messages.sublist(
                  conversation.messages.length - 50,
                )
                : conversation.messages;

        for (final msg in recentMessages) {
          messages.add({
            'role': msg.isUser ? 'user' : 'assistant',
            'content': msg.text,
          });
        }
      }
    }
    messages.add({'role': 'user', 'content': currentMessage});

    return messages;
  }

  String extractMessageType(String message) {
    final lowerMessage = message.toLowerCase();

    if (lowerMessage.contains('symptom') ||
        lowerMessage.contains('pain') ||
        lowerMessage.contains('fever') ||
        lowerMessage.contains('headache')) {
      return 'symptom';
    } else if (lowerMessage.contains('medication') ||
        lowerMessage.contains('medicine') ||
        lowerMessage.contains('drug') ||
        lowerMessage.contains('prescription')) {
      return 'medication';
    } else if (lowerMessage.contains('diet') ||
        lowerMessage.contains('nutrition') ||
        lowerMessage.contains('food') ||
        lowerMessage.contains('exercise')) {
      return 'wellness';
    } else if (lowerMessage.contains('advice') ||
        lowerMessage.contains('recommend') ||
        lowerMessage.contains('suggest')) {
      return 'advice';
    }
    return 'general';
  }
}
