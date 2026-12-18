class Note {
  final int? id;
  final String title;
  final String content;
  final String createdAt;
  final String? imagePath;
  final String category;
  final bool isFavorite;

  Note({
    this.id,
    required this.title,
    required this.content,
    required this.createdAt,
    this.imagePath,
    this.category = 'Pribadi',
    this.isFavorite = false,
  });

  // Mengubah objek Note menjadi Map untuk disimpan ke SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'createdAt': createdAt,
      'imagePath': imagePath,
      'category': category,
      'isFavorite': isFavorite ? 1 : 0,
    };
  }

  // Mengubah Map dari SQLite kembali menjadi objek Note
  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'],
      title: map['title'],
      content: map['content'],
      createdAt: map['createdAt'],
      imagePath: map['imagePath'] as String?,
      category: map['category'] as String? ?? 'Pribadi',
      isFavorite: (map['isFavorite'] as int? ?? 0) == 1,
    );
  }
}
