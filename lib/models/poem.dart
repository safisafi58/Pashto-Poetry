class Poem {
  const Poem({
    required this.id,
    required this.title,
    required this.poet,
    required this.text,
    required this.category,
    this.createdAt,
  });

  final String id;
  final String title;
  final String poet;
  final String text;
  final String category;
  final int? createdAt;

  factory Poem.fromMap(String id, Map<dynamic, dynamic> map) {
    return Poem(
      id: id,
      title: (map['title'] ?? '').toString(),
      poet: (map['poet'] ?? '').toString(),
      text: (map['text'] ?? '').toString(),
      category: (map['category'] ?? 'نور').toString(),
      createdAt: map['createdAt'] is int ? map['createdAt'] as int : null,
    );
  }

  Map<String, Object?> toMap() => {
        'title': title,
        'poet': poet,
        'text': text,
        'category': category,
        'createdAt': createdAt ?? DateTime.now().millisecondsSinceEpoch,
      };
}
