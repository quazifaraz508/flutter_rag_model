import 'reference.dart';

enum MessageRole { user, bot }

class Message {
  final int id;
  final MessageRole role;
  String content;
  List<Reference> references;
  bool isThinking;

  Message({
    required this.id,
    required this.role,
    required this.content,
    this.references = const [],
    this.isThinking = false,
  });
}
