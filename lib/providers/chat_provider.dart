import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/message.dart';
import '../models/reference.dart';
import '../services/api_service.dart';

class ChatProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  List<Message> _messages = [
    Message(
      id: 1,
      role: MessageRole.bot,
      content: "Hello! I can help you find information in your PDFs. Ask a question.",
    ),
  ];
  
  bool _isLoading = false;
  
  // Reference View State
  Reference? _selectedReference;
  bool _showReference = false;

  List<Message> get messages => _messages;
  bool get isLoading => _isLoading;
  Reference? get selectedReference => _selectedReference;
  bool get showReference => _showReference;

  void selectReference(Reference ref) {
    _selectedReference = ref;
    _showReference = true;
    notifyListeners();
  }

  void closeReference() {
    _showReference = false;
    _selectedReference = null;
    notifyListeners();
  }

  Future<void> sendMessage(String content) async {
    if (content.trim().isEmpty) return;

    // 1. Add User Message
    final userMsg = Message(
      id: DateTime.now().millisecondsSinceEpoch,
      role: MessageRole.user,
      content: content,
    );
    _messages.add(userMsg);
    notifyListeners();

    // 2. Add Bot Placeholder
    final botMsgId = DateTime.now().millisecondsSinceEpoch + 1;
    final botMsg = Message(
      id: botMsgId,
      role: MessageRole.bot,
      content: "",
      isThinking: true,
    );
    _messages.add(botMsg);
    _isLoading = true;
    notifyListeners();

    try {
      // Build history
      final history = _messages
          .where((m) => m.id != botMsgId && m.id != userMsg.id) // Exclude current interaction for strict history? 
          // React logic: buildHistory() maps all current messages BEFORE the new one?
          // React: "history: buildHistory()" called in handleSend. 
          // React buildHistory uses 'messages' state which includes all previous.
          .map((m) => {
                'role': m.role == MessageRole.bot ? 'assistant' : 'user',
                'content': m.content,
              })
          .toList();

      // Streaming
      final stream = _apiService.searchStream(content, history);
      
      String buffer = "";
      
      await for (String chunk in stream) {
        buffer += chunk;
        
        // Simple splitting by newline, handling partial lines
        // Note: This logic assumes the chunk boundaries don't break strict JSON structure unnecessarily
        // If a chunk ends in middle of a line, we wait.
        
        while (buffer.contains('\n')) {
          int newlineIndex = buffer.indexOf('\n');
          String line = buffer.substring(0, newlineIndex);
          buffer = buffer.substring(newlineIndex + 1);
          
          if (line.trim().isEmpty) continue;
          
          try {
            final data = jsonDecode(line);
            _processStreamData(botMsgId, data);
          } catch (e) {
            print("Error parsing JSON line: $e");
          }
        }
      }
      
      // Process remaining buffer if it's a complete JSON
      if (buffer.trim().isNotEmpty) {
         try {
            final data = jsonDecode(buffer);
            _processStreamData(botMsgId, data);
          } catch (e) {
             print("Error parsing final chunk: $e");
          }
      }

    } catch (e) {
      print("Error sending message: $e");
      _messages.add(Message(
        id: DateTime.now().millisecondsSinceEpoch + 2,
        role: MessageRole.bot,
        content: "Sorry, I couldn't connect to the server.",
      ));
    } finally {
      // Find the bot message and stop thinking
      final index = _messages.indexWhere((m) => m.id == botMsgId);
      if (index != -1) {
        _messages[index].isThinking = false;
      }
      _isLoading = false;
      notifyListeners();
    }
  }

  void _processStreamData(int botMsgId, Map<String, dynamic> data) {
    final index = _messages.indexWhere((m) => m.id == botMsgId);
    if (index == -1) return;

    final msg = _messages[index];
    msg.isThinking = false; // Got data, so not thinking (or at least executing)

    if (data['type'] == 'references') {
      final List<dynamic> refsJson = data['data'];
      msg.references = refsJson.map((item) => Reference.fromJson(item, 0)).toList(); 
      // Note: Setting IDs might be needed if not provided by backend properly, using index 0 for now or map index
    } else if (data['type'] == 'answer_chunk') {
      msg.content += data['data'];
    } else if (data['type'] == 'error') {
      msg.content += "\nError: ${data['data']}";
    }
    
    notifyListeners();
  }
}
