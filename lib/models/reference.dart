class Reference {
  final int id;
  final String pdfName;
  final int pageNumber;
  final String text;
  final double similarity;
  final String? imageUrl;

  Reference({
    required this.id,
    required this.pdfName,
    required this.pageNumber,
    required this.text,
    required this.similarity,
    this.imageUrl,
  });

  factory Reference.fromJson(Map<String, dynamic> json, int defaultId) {
    return Reference(
      id: defaultId,
      pdfName: json['pdf_name'] ?? '',
      pageNumber: json['page_number'] ?? 0,
      text: json['content'] ?? '', // 'content' in JSON maps to text
      similarity: (json['similarity'] ?? 0.0).toDouble(),
      imageUrl: json['image_url'],
    );
  }
}
