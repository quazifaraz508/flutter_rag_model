class PDFDocument {
  final int id;
  final String title;
  final DateTime uploadedAt;

  PDFDocument({
    required this.id,
    required this.title,
    required this.uploadedAt,
  });

  factory PDFDocument.fromJson(Map<String, dynamic> json) {
    return PDFDocument(
      id: json['id'],
      title: json['title'],
      uploadedAt: DateTime.parse(json['uploaded_at']),
    );
  }
}
