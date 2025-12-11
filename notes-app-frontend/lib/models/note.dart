class Note {
  final int? id;
  final String title;
  final String description;
  final String colorTag;
  final String? imageBase64;
  final String createdAt;
  final String updatedAt;

  Note({
    this.id,
    required this.title,
    required this.description,
    required this.colorTag,
    this.imageBase64,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      id: json['id'],
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      colorTag: json['colorTag'] ?? 'yellow',
      imageBase64: json['imageBase64'],
      createdAt: json['createdAt'] ?? DateTime.now().toString(),
      updatedAt: json['updatedAt'] ?? DateTime.now().toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'colorTag': colorTag,
      'imageBase64': imageBase64,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }
}
